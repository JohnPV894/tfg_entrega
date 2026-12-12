import { Router } from 'express';
import { leerTarjeta, guardarTarjeta } from '../servicios/servicioPago.js';
import { rateLimit } from 'express-rate-limit';
import {
  ErrorAutenticacion,
  actualizarCuenta,
  eliminarCuenta,
  descartarRestablecimiento,
  obtenerUsuarioSesion,
  generarRestablecimiento,
  iniciarSesion,
  registrarCuenta,
  eliminarSesion,
  restablecerContrasena,
} from '../servicios/servicioAutenticacion.js';
import { enlaceRestablecimiento, enviarRestablecimiento, enviarBienvenida } from '../servicios/servicioCorreoCuenta.js';
import { ErrorDolibarr, obtenerProducto, esIdProducto } from '../servicios/servicioDolibarr.js';
import { obtenerResenaPropia, guardarResena } from '../servicios/servicioResenas.js';
import { eliminarDireccion, guardarDireccion, listarDirecciones } from '../servicios/servicioDirecciones.js';
import { confirmarPedido, consultarPedido, descargarFactura, listarPedidos, reportarIncidencia, solicitarDevolucion } from '../servicios/servicioPedidos.js';
import { actualizarProductosGuardados, leerProductosGuardados } from '../servicios/servicioProductosGuardados.js';

async function presentarPerfil(peticion) {
  const usuario = await obtenerUsuarioSesion(leerToken(peticion));
  if (!usuario) throw new ErrorAutenticacion(401, 'Inicia sesión para acceder a tu perfil.');
  return usuario;
}

async function autorResena(peticion) {
  if (!esIdProducto(peticion.params.id)) throw new ErrorAutenticacion(400, 'Producto inválido.');
  const usuario = await obtenerUsuarioSesion(leerToken(peticion));
  if (!usuario) throw new ErrorAutenticacion(401, 'Inicia sesión para valorar el producto.');
  return usuario;
}

async function enviarCorreoRestablecimiento(cuerpoSolicitud) {
  const solicitudHttp = await generarRestablecimiento(cuerpoSolicitud);
  if (!solicitudHttp) return;
  try {
    await enviarRestablecimiento(solicitudHttp.email, enlaceRestablecimiento(solicitudHttp.token));
  } catch (error) {
    await descartarRestablecimiento(solicitudHttp.userId, solicitudHttp.token);
    throw error;
  }
}

function informarErrorCorreo(error) {
  console.error('BitUno: no se pudo enviar un correo de cuenta.', error.message);
}

const nombreCookie = 'bituno_session';
const nombreCookieAnterior = 'corebyte_session';

function leerToken(peticion) {
  const cookies = peticion.headers.cookie;
  return cookies?.match(/(?:^|;\s*)bituno_session=([a-f0-9]{64})(?:;|$)/)?.[1]
    ?? cookies?.match(/(?:^|;\s*)corebyte_session=([a-f0-9]{64})(?:;|$)/)?.[1]
    ?? '';
}

function opcionesCookie(peticion) {
  return { httpOnly: true, sameSite: 'lax', secure: peticion.secure || process.env.NODE_ENV === 'production', path: '/api/auth' };
}

function gestionar(handler) {
  return async (peticion, respuestaHttp, siguiente) => {
    try {
      await handler(peticion, respuestaHttp);
    } catch (error) {
      if (error instanceof ErrorAutenticacion || error instanceof ErrorDolibarr) {
        return respuestaHttp.status(error.status).json({ message: error.message });
      }
      return siguiente(error);
    }
  };
}

export default function crearRutasAutenticacion(origenesPermitidos) {
  const enrutador = Router();
  const limitarIntentos = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 20,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    message: { message: 'Demasiados intentos. Inténtalo de nuevo en unos minutos.' },
  });

  enrutador.use((peticion, respuestaHttp, siguiente) => {
    respuestaHttp.set('Cache-Control', 'no-store');
    if (peticion.method !== 'POST') return siguiente();
    const origen = peticion.get('Origin');
    if ((origen && origen !== peticion.protocol + '://' + peticion.get('host') && !origenesPermitidos.includes(origen)) ||
        peticion.get('Sec-Fetch-Site') === 'cross-site') {
      return respuestaHttp.status(403).json({ message: 'Origen de la solicitud no permitido.' });
    }
    if (!peticion.is('application/json')) {
      return respuestaHttp.status(415).json({ message: 'La solicitud debe enviar JSON.' });
    }
    return siguiente();
  });

  function iniciarSesionHttp(operacion, estado, alCompletar) {
    return gestionar(async (peticion, respuestaHttp) => {
      const { token, maxAge: duracionMaxima, user: usuario } = await operacion(peticion.body, leerToken(peticion));
      respuestaHttp.clearCookie(nombreCookieAnterior, opcionesCookie(peticion));
      respuestaHttp.cookie(nombreCookie, token, { ...opcionesCookie(peticion), maxAge: duracionMaxima });
      respuestaHttp.status(estado).json({ user: usuario });
      if (alCompletar) void alCompletar(usuario).catch(informarErrorCorreo);
    });
  }

  enrutador.post('/register', limitarIntentos, iniciarSesionHttp(registrarCuenta, 201, enviarBienvenida));
  enrutador.post('/login', limitarIntentos, iniciarSesionHttp(iniciarSesion, 200));
  enrutador.post('/forgot-password', limitarIntentos, (peticion, respuestaHttp) => {
    respuestaHttp.status(202).json({ message: 'Si existe una cuenta con ese correo, te enviaremos un enlace para cambiar la contraseña.' });
    void enviarCorreoRestablecimiento(peticion.body).catch(informarErrorCorreo);
  });
  enrutador.post('/reset-password', limitarIntentos, gestionar(async (peticion, respuestaHttp) => {
    await restablecerContrasena(peticion.body);
    respuestaHttp.clearCookie(nombreCookieAnterior, opcionesCookie(peticion))
      .clearCookie(nombreCookie, opcionesCookie(peticion)).status(204).end();
  }));
  enrutador.get('/me', gestionar(async (peticion, respuestaHttp) => {
    respuestaHttp.json({ user: await obtenerUsuarioSesion(leerToken(peticion)) });
  }));
  enrutador.get('/productos-guardados', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    if (peticion.query.usuarioId !== String(id)) throw new ErrorAutenticacion(401, 'La sesión cambió. Vuelve a iniciar sesión.');
    respuestaHttp.json(await leerProductosGuardados(id));
  }));
  enrutador.post('/productos-guardados', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    if (peticion.body?.usuarioId !== String(id)) throw new ErrorAutenticacion(401, 'La sesión cambió. Vuelve a iniciar sesión.');
    respuestaHttp.json(await actualizarProductosGuardados(id, peticion.body));
  }));
  enrutador.get('/profile/pago', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    respuestaHttp.set('Cache-Control', 'no-store').json({ tarjeta: await leerTarjeta(id) });
  }));
  enrutador.post('/profile/pago', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    respuestaHttp.json({ tarjeta: await guardarTarjeta(id, peticion.body) });
  }));
  enrutador.get('/profile', gestionar(async (peticion, respuestaHttp) => {
    const usuario = await presentarPerfil(peticion);
    const [envio, facturacion] = await Promise.all([
      listarDirecciones(usuario.id, 'envio'), listarDirecciones(usuario.id, 'facturacion'),
    ]);
    respuestaHttp.json({ user: usuario, direcciones: { envio, facturacion } });
  }));
  enrutador.post('/profile/account', limitarIntentos, gestionar(async (peticion, respuestaHttp) => {
    respuestaHttp.json({ user: await actualizarCuenta(await presentarPerfil(peticion), peticion.body, leerToken(peticion)) });
  }));
  enrutador.post('/profile/account/eliminar', limitarIntentos, gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    await eliminarCuenta(id, peticion.body, leerToken(peticion));
    respuestaHttp.clearCookie(nombreCookieAnterior, opcionesCookie(peticion))
      .clearCookie(nombreCookie, opcionesCookie(peticion)).status(204).end();
  }));
  for (const tipo of ['envio', 'facturacion']) {
    const ruta = `/profile/direcciones/${tipo}`;
    enrutador.post([ruta, `${ruta}/:direccionId`], gestionar(async (peticion, respuestaHttp) => {
      const { id } = await presentarPerfil(peticion);
      respuestaHttp.json({ direcciones: await guardarDireccion(id, tipo, peticion.body, peticion.params.direccionId) });
    }));
    enrutador.post(`${ruta}/:direccionId/quitar`, gestionar(async (peticion, respuestaHttp) => {
      const { id } = await presentarPerfil(peticion);
      respuestaHttp.json({ direcciones: await eliminarDireccion(id, tipo, peticion.params.direccionId) });
    }));
  }
  enrutador.get('/pedidos', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    respuestaHttp.json({ pedidos: await listarPedidos(id) });
  }));
  enrutador.get('/pedidos/:id', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    respuestaHttp.json({ pedido: await consultarPedido(id, peticion.params.id) });
  }));
  enrutador.get('/pedidos/:id/factura', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    const pdf = await descargarFactura(id, peticion.params.id);
    respuestaHttp.set('Cache-Control', 'private, no-store')
      .attachment(`factura-pedido-${peticion.params.id}.pdf`).send(pdf);
  }));
  enrutador.post('/pedidos', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    respuestaHttp.json({ pedido: await confirmarPedido(id, peticion.body) });
  }));
  enrutador.post('/pedidos/:id/incidencias', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    const referencia = await reportarIncidencia(id, peticion.params.id, peticion.body);
    respuestaHttp.status(201).json({ referencia });
  }));
  enrutador.post('/pedidos/:id/devolucion', gestionar(async (peticion, respuestaHttp) => {
    const { id } = await presentarPerfil(peticion);
    respuestaHttp.json({ pedido: await solicitarDevolucion(id, peticion.params.id) });
  }));
  enrutador.get('/reviews/:id', gestionar(async (peticion, respuestaHttp) => {
    const usuario = await autorResena(peticion);
    respuestaHttp.json({ review: await obtenerResenaPropia(peticion.params.id, usuario.id) });
  }));
  enrutador.post('/reviews/:id', gestionar(async (peticion, respuestaHttp) => {
    const usuario = await autorResena(peticion);
    const { rating: calificacion, title: titulo, comment: comentario = '' } = peticion.body ?? {};
    if (titulo !== undefined && (typeof titulo !== 'string' || titulo.trim().length > 120)) {
      throw new ErrorAutenticacion(400, 'El título de la reseña admite un máximo de 120 caracteres.');
    }
    if (!Number.isInteger(calificacion) || calificacion < 1 || calificacion > 5 ||
        typeof comentario !== 'string' || comentario.trim().length > 1000) {
      throw new ErrorAutenticacion(400, 'Selecciona de 1 a 5 estrellas y escribe como máximo 1000 caracteres.');
    }
    if (!await obtenerProducto(peticion.params.id)) throw new ErrorAutenticacion(404, 'Producto no encontrado.');
    await guardarResena(peticion.params.id, usuario.id, calificacion, titulo?.trim() ?? null, comentario.trim());
    respuestaHttp.status(204).end();
  }));
  enrutador.post('/logout', gestionar(async (peticion, respuestaHttp) => {
    await eliminarSesion(leerToken(peticion));
    respuestaHttp.clearCookie(nombreCookieAnterior, opcionesCookie(peticion))
      .clearCookie(nombreCookie, opcionesCookie(peticion)).status(204).end();
  }));
  return enrutador;
}
