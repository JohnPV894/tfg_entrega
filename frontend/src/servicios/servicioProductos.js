const URL_BASE_API = (import.meta.env.VITE_API_URL || '/api').replace(
  /\/+$/,
  ''
);

/**
 * Realiza una petición a la API REST del backend y lanza un error legible
 * si el servidor Express o Dolibarr no responden.
 */
async function solicitarJson(rutaApi, senal) {
  let respuesta;

  try {
    respuesta = await fetch(`${URL_BASE_API}${rutaApi}`, { signal: senal });
  } catch (error) {
    if (senal?.aborted) throw error;
    throw new Error(
      'No se pudo contactar con el servidor backend. Verifica que la API Express esté en ejecución.'
    );
  }

  let datosEnviados = null;
  try {
    datosEnviados = await respuesta.json();
  } catch {
    datosEnviados = null;
  }

  if (!respuesta.ok) {
    const mensaje =
      datosEnviados?.message ||
      datosEnviados?.error ||
      `Error HTTP ${respuesta.status} al consultar los productos en Dolibarr.`;
    throw new Error(mensaje);
  }

  return datosEnviados;
}

export function obtenerDatosLegales(senal) {
  return solicitarJson('/datos-legales', senal);
}

export function consultarResenasProducto(id, desplazamiento = 0, senal) {
  return solicitarJson(`/products/${encodeURIComponent(id)}/reviews?offset=${desplazamiento}`, senal);
}

export async function consultarProductos(senal) {
  const datosRecibidos = await solicitarJson('/products', senal);
  if (!Array.isArray(datosRecibidos?.products)) {
    throw new Error('La respuesta de la API no contiene una lista válida de productos.');
  }
  return datosRecibidos.products;
}

export async function consultarProductoPorId(id) {
  const datosRecibidos = await solicitarJson(`/products/${encodeURIComponent(id)}`);
  if (!datosRecibidos?.product) {
    throw new Error('No se encontró el producto solicitado en Dolibarr.');
  }
  return datosRecibidos.product;
}

