import { obtenerGrupoConexiones } from '../configuracion/baseDeDatos.js';
import { ErrorAutenticacion } from './servicioAutenticacion.js';
import { obtenerProducto, esIdProducto, listarProductos } from './servicioDolibarr.js';

const sinProductos = () => ({ favorites: [], cart: {} });

function leerContenido(fila) {
  const contenido = fila?.contenido;
  return typeof contenido === 'string' ? JSON.parse(contenido) : contenido ?? sinProductos();
}

export async function leerProductosGuardados(usuarioId) {
  const [[fila]] = await obtenerGrupoConexiones().execute(
    'SELECT contenido FROM corebyte_productos_guardados WHERE usuario_id = ?', [usuarioId],
  );
  return leerContenido(fila);
}

function solicitudInvalida() {
  return new ErrorAutenticacion(400, 'La solicitud contiene productos o cantidades inválidas.');
}

function leerCantidades(datos) {
  if (!datos || typeof datos !== 'object' || Array.isArray(datos)) throw solicitudInvalida();
  const entradas = Object.entries(datos);
  if (entradas.some(([id, cantidad]) => !esIdProducto(id) || !Number.isSafeInteger(cantidad) || cantidad <= 0)) {
    throw solicitudInvalida();
  }
  return entradas;
}

async function prepararCambio({ accion, id, cantidad, anterior, guardar, cart: carrito, favorites: favoritos }) {
  switch (accion) {
    case 'favorito':
      if (typeof id !== 'string' || !esIdProducto(id) || typeof guardar !== 'boolean') throw solicitudInvalida();
      if (guardar && !await obtenerProducto(id)) throw new ErrorAutenticacion(404, 'El producto ya no está disponible.');
      return contenido => {
        const ids = new Set(contenido.favorites);
        if (guardar) ids.add(id);
        else ids.delete(id);
        contenido.favorites = [...ids];
      };
    case 'cantidad': {
      if (typeof id !== 'string' || !esIdProducto(id) || !Number.isSafeInteger(cantidad) || cantidad < 0 ||
          !Number.isSafeInteger(anterior) || anterior < 0) {
        throw solicitudInvalida();
      }
      const producto = cantidad > anterior ? await obtenerProducto(id) : null;
      return contenido => {
        if (cantidad > 0 && (contenido.cart[id] ?? 0) !== anterior) {
          throw new ErrorAutenticacion(409, 'El carrito cambió. Revisa la cantidad actual.');
        }
        if (cantidad > anterior && cantidad > Math.floor(producto?.stock ?? 0)) {
          throw new ErrorAutenticacion(409, 'La cantidad supera las existencias disponibles.');
        }
        if (cantidad > 0) contenido.cart[id] = cantidad;
        else delete contenido.cart[id];
      };
    }
    case 'agregar': {
      const entradas = leerCantidades(carrito);
      if (!entradas.length) throw solicitudInvalida();
      const productos = new Map(entradas.length === 1
        ? [[entradas[0][0], await obtenerProducto(entradas[0][0])]]
        : (await listarProductos()).map(producto => [producto.id, producto]));
      return contenido => {
        for (const [idProducto, unidades] of entradas) {
          const producto = productos.get(idProducto);
          const total = (contenido.cart[idProducto] ?? 0) + unidades;
          if (total > Math.floor(producto?.stock ?? 0)) {
            throw new ErrorAutenticacion(409, producto
              ? `Revisa el stock de ${producto.name}.`
              : 'Un producto ya no está disponible.');
          }
          contenido.cart[idProducto] = total;
        }
      };
    }
    case 'fusionar': {
      const entradas = leerCantidades(carrito);
      if (!Array.isArray(favoritos) || favoritos.some(idProducto => typeof idProducto !== 'string' || !esIdProducto(idProducto))) {
        throw solicitudInvalida();
      }
      const catalogo = new Map((await listarProductos()).map(producto => [producto.id, producto]));
      return contenido => {
        contenido.favorites = [...new Set([...contenido.favorites, ...favoritos.filter(idProducto => catalogo.has(idProducto))])];
        for (const [idProducto, unidades] of entradas) {
          const existencias = Math.floor(catalogo.get(idProducto)?.stock ?? 0);
          const total = Math.min(existencias, Math.max(unidades, contenido.cart[idProducto] ?? 0));
          if (total > 0) contenido.cart[idProducto] = total;
          else delete contenido.cart[idProducto];
        }
      };
    }
    case 'finalizar': {
      const revisado = leerCantidades(carrito);
      return contenido => {
        if (Object.keys(contenido.cart).length !== revisado.length ||
            revisado.some(([idProducto, unidades]) => contenido.cart[idProducto] !== unidades)) {
          throw new ErrorAutenticacion(409, 'El carrito cambió mientras se registraba el pedido.');
        }
        contenido.cart = {};
      };
    }
    default:
      throw solicitudInvalida();
  }
}

export async function actualizarProductosGuardados(usuarioId, datos) {
  const aplicar = await prepararCambio(datos ?? {});
  const conexion = await obtenerGrupoConexiones().getConnection();
  try {
    await conexion.beginTransaction();
    await conexion.execute(
      `INSERT INTO corebyte_productos_guardados (usuario_id, contenido) VALUES (?, ?)
       ON DUPLICATE KEY UPDATE usuario_id = usuario_id`, [usuarioId, JSON.stringify(sinProductos())],
    );
    const [[fila]] = await conexion.execute(
      'SELECT contenido FROM corebyte_productos_guardados WHERE usuario_id = ? FOR UPDATE', [usuarioId],
    );
    const contenido = leerContenido(fila);
    aplicar(contenido);
    await conexion.execute(
      'UPDATE corebyte_productos_guardados SET contenido = ? WHERE usuario_id = ?', [JSON.stringify(contenido), usuarioId],
    );
    await conexion.commit();
    return contenido;
  } catch (error) {
    await conexion.rollback();
    throw error;
  } finally {
    conexion.release();
  }
}
