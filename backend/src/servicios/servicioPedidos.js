import { execFile } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { obtenerGrupoConexiones } from '../configuracion/baseDeDatos.js';
import { ErrorAutenticacion } from './servicioAutenticacion.js';
import { esIdProducto, listarProductos } from './servicioDolibarr.js';
import { validarDireccion } from './servicioPerfil.js';
import { validarFacturacion } from './servicioFacturacion.js';

const costosEntrega = new Map([['estandar', 0], ['express', 599]]);
const metodosPago = new Set(['visa', 'mastercard', 'transferencia']);
const columnasHistorial = 'id, articulos, total_centavos, creado_en, devolucion_solicitada_en';
const puentePedidos = fileURLToPath(new URL('../../scripts/registrar-pedido.php', import.meta.url));

function registrarEnDolibarr(pedido, accion = 'comprar') {
  return new Promise((resolve, reject) => {
    const proceso = execFile(process.env.PHP_EXECUTABLE || 'php', [puentePedidos, accion], {
      encoding: 'buffer',
      maxBuffer: 16 * 1024 * 1024,
      timeout: 60000,
      windowsHide: true,
    }, (error, salida, registro) => {
      const diagnostico = registro?.toString() || '';
      if (accion === 'incidencia') {
        if (!error) {
          try {
            const { referencia } = JSON.parse(salida.toString());
            if (typeof referencia === 'string' && referencia.trim()) return resolve(referencia);
          } catch {
            console.error('Respuesta inválida de Dolibarr al registrar la incidencia.');
          }
        }
        console.error('Error al registrar la incidencia:', diagnostico.trim());
        return reject(new ErrorAutenticacion(503, 'No pudimos registrar la incidencia. Intenta de nuevo más tarde.'));
      }
      if (accion === 'descargar') {
        if (!error && salida.subarray(0, 5).toString() === '%PDF-') return resolve(salida);
        return reject(new ErrorAutenticacion(503, 'La factura no está disponible. Intenta de nuevo más tarde.'));
      }
      if (!error) {
        if (diagnostico.trim()) console.warn('BitUno:', diagnostico.trim());
        return resolve();
      }
      if (accion === 'comprar' && error.code === 42) {
        return reject(new ErrorAutenticacion(409, 'Ya no hay suficientes unidades. Revisa las cantidades del carrito.'));
      }
      console.error('BitUno: error al registrar el pedido en Dolibarr.', diagnostico.trim() || error.code);
      reject(new ErrorAutenticacion(503, 'No pudimos registrar el pedido en Dolibarr. Intenta de nuevo.'));
    });
    proceso.stdin.on('error', () => {});
    proceso.stdin.end(JSON.stringify(pedido));
  });
}

export function iniciarReintentosFacturas() {
  setInterval(() => {
    registrarEnDolibarr({}, 'reintentar').catch(() => console.warn('No se pudo procesar la cola de facturas.'));
  }, 60000).unref();
}

function presentarPedido(fila) {
  return {
    id: fila.id,
    referencia: `DEMO-${fila.id}`,
    articulos: fila.articulos,
    total: Number(fila.total_centavos) / 100,
    creadoEn: fila.creado_en,
    devolucionSolicitadaEn: fila.devolucion_solicitada_en,
  };
}

async function buscarConfirmacion(usuarioId, clave) {
  const [[fila]] = await obtenerGrupoConexiones().execute(
    `SELECT ${columnasHistorial} FROM corebyte_pedidos WHERE usuario_id = ? AND clave_confirmacion = ?`,
    [usuarioId, clave],
  );
  return fila ? presentarPedido(fila) : null;
}

export async function listarPedidos(usuarioId) {
  const [filas] = await obtenerGrupoConexiones().execute(
    `SELECT ${columnasHistorial} FROM corebyte_pedidos WHERE usuario_id = ? ORDER BY id DESC`,
    [usuarioId],
  );
  return filas.map(presentarPedido);
}

export async function consultarPedido(usuarioId, pedidoId) {
  if (!/^[1-9]\d{0,9}$/.test(pedidoId)) throw new ErrorAutenticacion(404, 'Pedido no encontrado.');
  const [[fila]] = await obtenerGrupoConexiones().execute(
    `SELECT ${columnasHistorial}, entrega, pago, direccion_envio FROM corebyte_pedidos WHERE usuario_id = ? AND id = ?`,
    [usuarioId, pedidoId],
  );
  if (!fila) throw new ErrorAutenticacion(404, 'Pedido no encontrado.');
  return { ...presentarPedido(fila), entrega: fila.entrega, pago: fila.pago, direccionEnvio: fila.direccion_envio };
}

export async function reportarIncidencia(usuarioId, pedidoId, datos) {
  const asunto = typeof datos?.asunto === 'string' ? datos.asunto.trim() : '';
  const descripcion = typeof datos?.descripcion === 'string' ? datos.descripcion.trim() : '';
  if (!['Entrega', 'Producto dañado', 'Artículo incorrecto', 'Faltan artículos', 'Facturación', 'Devolución', 'Otro'].includes(datos?.motivo)
      || !['LOW', 'NORMAL', 'HIGH'].includes(datos?.prioridad)
      || !asunto || asunto.length > 100 || /[<>\r\n]/.test(asunto)
      || descripcion.length < 10 || descripcion.length > 3000) {
    throw new ErrorAutenticacion(400, 'Revisa el motivo, la prioridad, el asunto y la descripción (mínimo 10 caracteres).');
  }
  const { id, articulos } = await consultarPedido(usuarioId, pedidoId);
  const articulo = articulos.find(item => String(item.id) === datos.articulo);
  if (datos.articulo && !articulo) throw new ErrorAutenticacion(400, 'Selecciona un artículo del pedido.');
  return registrarEnDolibarr({
    usuarioId, id, asunto, descripcion, motivo: datos.motivo, prioridad: datos.prioridad,
    articulo: articulo?.nombre ?? 'Pedido completo',
  }, 'incidencia');
}

export async function descargarFactura(usuarioId, pedidoId) {
  const { id } = await consultarPedido(usuarioId, pedidoId);
  return registrarEnDolibarr({ usuarioId, id }, 'descargar');
}

export async function confirmarPedido(usuarioId, datos) {
  const { clave, articulos, entrega, pago } = datos ?? {};
  const correo = typeof datos?.correo === 'string' ? datos.correo.trim() : '';
  if (typeof clave !== 'string' || !/^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/.test(clave)) {
    throw new ErrorAutenticacion(400, 'La confirmación del pedido no es válida.');
  }
  const previo = await buscarConfirmacion(usuarioId, clave);
  if (previo) return previo;

  if (correo.length > 254 || !/^[^\s@]+@[^\s@]+$/.test(correo) || !costosEntrega.has(entrega) || !metodosPago.has(pago)) {
    throw new ErrorAutenticacion(400, 'Revisa el correo, la opción de entrega y el método de pago.');
  }
  if (!Array.isArray(articulos) || !articulos.length || !articulos.every(articulo =>
    typeof articulo?.id === 'string' && esIdProducto(articulo.id) &&
    Number.isSafeInteger(articulo.cantidad) && articulo.cantidad > 0 &&
    Number.isSafeInteger(articulo.precioCentavos) && articulo.precioCentavos >= 0
  ) || new Set(articulos.map(({ id }) => id)).size !== articulos.length) {
    throw new ErrorAutenticacion(400, 'Revisa los productos y las cantidades del carrito.');
  }
  const direccionEnvio = validarDireccion(datos.direccionEnvio);
  const direccionFacturacion = validarFacturacion(datos.direccionFacturacion);

  const catalogo = new Map((await listarProductos()).map(producto => [producto.id, producto]));
  const lineas = articulos.map(({ id, cantidad, precioCentavos }) => {
    const producto = catalogo.get(id);
    if (!producto || producto.stock < cantidad || Math.round(producto.price * 100) !== precioCentavos) {
      throw new ErrorAutenticacion(409, 'Cambiaron los precios o las existencias. Revisa el carrito antes de continuar.');
    }
    const precioAnteriorCentavos = Math.round(producto.oldPrice * 100);
    return {
      id, nombre: producto.name, cantidad, precioCentavos,
      ...(precioAnteriorCentavos > precioCentavos && { precioAnteriorCentavos }),
    };
  });
  const totalCentavos = lineas.reduce((total, linea) =>
    total + linea.cantidad * linea.precioCentavos, costosEntrega.get(entrega));
  if (!Number.isSafeInteger(totalCentavos)) throw new ErrorAutenticacion(400, 'El total del pedido supera el máximo permitido.');

  await registrarEnDolibarr({
    usuarioId, clave, correo, direccionEnvio, direccionFacturacion, lineas,
    entrega, pago, totalCentavos, envioCentavos: costosEntrega.get(entrega),
  });
  const confirmado = await buscarConfirmacion(usuarioId, clave);
  if (!confirmado) throw new ErrorAutenticacion(503, 'No pudimos registrar el pedido en Dolibarr. Intenta de nuevo.');
  return confirmado;
}

export async function solicitarDevolucion(usuarioId, pedidoId) {
  if (!/^[1-9]\d{0,9}$/.test(pedidoId)) throw new ErrorAutenticacion(404, 'Pedido no encontrado.');
  await obtenerGrupoConexiones().execute(
    `UPDATE corebyte_pedidos SET devolucion_solicitada_en = COALESCE(devolucion_solicitada_en, UTC_TIMESTAMP())
     WHERE usuario_id = ? AND id = ?`,
    [usuarioId, pedidoId],
  );
  const [[fila]] = await obtenerGrupoConexiones().execute(
    `SELECT ${columnasHistorial} FROM corebyte_pedidos WHERE usuario_id = ? AND id = ?`,
    [usuarioId, pedidoId],
  );
  if (!fila) throw new ErrorAutenticacion(404, 'Pedido no encontrado.');
  return presentarPedido(fila);
}
