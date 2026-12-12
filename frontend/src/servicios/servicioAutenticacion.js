const baseApi = (import.meta.env.VITE_API_URL || '/api').replace(/\/+$/, '');

export async function descargarFactura(id) {
  const respuesta = await fetch(`${baseApi}/auth/pedidos/${id}/factura`, { credentials: 'include' });
  if (!respuesta.ok || !respuesta.headers.get('content-type')?.startsWith('application/pdf')) {
    throw new Error('No pudimos descargar la factura. Intenta de nuevo más tarde.');
  }
  const enlace = document.createElement('a');
  enlace.href = URL.createObjectURL(await respuesta.blob());
  enlace.download = `factura-pedido-${id}.pdf`;
  enlace.click();
  setTimeout(() => URL.revokeObjectURL(enlace.href), 60000);
}

export async function solicitarJsonConAutenticacion(rutaApi, cuerpoSolicitud, senal) {
  const respuesta = await fetch(baseApi + '/auth/' + rutaApi, {
    credentials: 'include',
    signal: senal,
    ...(cuerpoSolicitud && {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(cuerpoSolicitud),
    }),
  });

  if (respuesta.status === 204) return null;

  const datosEnviados = await respuesta.json().catch(() => null);
  if (!respuesta.ok || !datosEnviados) {
    const error = new Error(datosEnviados?.message || 'No se pudo contactar con el servicio de acceso.');
    error.status = respuesta.status;
    throw error;
  }
  return datosEnviados;
}

export async function solicitarConAutenticacion(rutaApi, cuerpoSolicitud, senal) {
  const datosEnviados = await solicitarJsonConAutenticacion(rutaApi, cuerpoSolicitud, senal);
  return datosEnviados?.user ?? null;
}
