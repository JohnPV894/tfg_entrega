import {
  comprobarDolibarr,
  ErrorDolibarr,
  obtenerProducto,
  obtenerImagenProducto,
  esIdProducto,
  listarProductos,
} from '../servicios/servicioDolibarr.js';
import { listarResenas, resumenesResenas } from '../servicios/servicioResenas.js';
import { urlPublicaProducto } from './vistaPreviaProducto.js';

function conCalificacion(producto, resumen) {
  const { rating: calificacion, reviewsCount } = resumen;
  return { ...producto, rating: calificacion, reviewsCount };
}

function enviarError(respuestaHttp, error) {
  const conocidos = error instanceof ErrorDolibarr;
  if (!conocidos) console.error('Error inesperado al consultar Dolibarr:', error);
  return respuestaHttp.status(conocidos ? error.status : 500).json({
    error: 'Error al consultar Dolibarr',
    message: conocidos ? error.message : 'Ocurrió un error al consultar el catálogo.',
  });
}

function conIdProducto(handler) {
  return async (peticion, respuestaHttp) => {
    const { id } = peticion.params;
    if (!esIdProducto(id)) {
      return respuestaHttp.status(400).json({
        error: 'Identificador inválido',
        message: 'El identificador debe ser un ID numérico de producto de Dolibarr.',
      });
    }

    try {
      return await handler(id, respuestaHttp);
    } catch (error) {
      return enviarError(respuestaHttp, error);
    }
  };
}

export async function comprobarEstado(_req, respuestaHttp) {
  try {
    await comprobarDolibarr();
    return respuestaHttp.json({ ok: true, database: 'connected', name: 'dolibarr' });
  } catch (error) {
    return respuestaHttp.status(503).json({
      ok: false,
      database: 'disconnected',
      name: 'dolibarr',
      message: error instanceof ErrorDolibarr ? error.message : 'Falló la comprobación de Dolibarr.',
    });
  }
}

export async function obtenerProductos(_req, respuestaHttp) {
  try {
    const catalogo = await listarProductos();
    const resumenes = await resumenesResenas(catalogo.map(producto => producto.id));
    const productos = catalogo.map(producto => conCalificacion(producto, resumenes.get(producto.id)));
    return respuestaHttp.json({ count: productos.length, products: productos });
  } catch (error) {
    return enviarError(respuestaHttp, error);
  }
}

export const obtenerProductoPorId = conIdProducto(async (id, respuestaHttp) => {
  const producto = await obtenerProducto(id);
  if (!producto) {
    return respuestaHttp.status(404).json({
      error: 'Producto no encontrado',
      message: 'No existe un producto a la venta con ese identificador.',
    });
  }
  const resumenes = await resumenesResenas([id]);
  return respuestaHttp.json({
    product: {
      ...conCalificacion(producto, resumenes.get(id)),
      urlPublica: urlPublicaProducto(id)?.href ?? null,
    },
  });
});

export async function obtenerResenasProducto(peticion, respuestaHttp) {
  const { id } = peticion.params;
  const desplazamiento = peticion.query.offset === undefined ? 0 : Number(peticion.query.offset);
  if (!esIdProducto(id) || !Number.isSafeInteger(desplazamiento) || desplazamiento < 0) {
    return respuestaHttp.status(400).json({ message: 'Producto o página de reseñas inválidos.' });
  }
  try {
    const [resumenes, pagina] = await Promise.all([resumenesResenas([id]), listarResenas(id, desplazamiento)]);
    return respuestaHttp.json({ summary: resumenes.get(id), ...pagina });
  } catch (error) {
    console.error('Error al consultar reseñas:', error);
    return respuestaHttp.status(500).json({ message: 'No se pudieron cargar las reseñas.' });
  }
}

export const obtenerImagen = conIdProducto(async (id, respuestaHttp) => {
  const imagen = await obtenerImagenProducto(id);
  if (!imagen) return respuestaHttp.status(404).end();
  if (imagen.rutaLocal) return respuestaHttp.set('Cache-Control', 'no-store').redirect(imagen.rutaLocal);
  return respuestaHttp.set('X-Content-Type-Options', 'nosniff').type(imagen.type).send(imagen.bytes);
});
