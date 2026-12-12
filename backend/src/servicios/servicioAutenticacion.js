import { createHash, randomBytes, scrypt, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';
import { obtenerGrupoConexiones } from '../configuracion/baseDeDatos.js';

const derivarClave = promisify(scrypt);
const opcionesScrypt = { N: 32768, r: 8, p: 3, maxmem: 64 * 1024 * 1024 };
const patronToken = /^[a-f0-9]{64}$/;

export class ErrorAutenticacion extends Error {
  constructor(estado, mensaje) {
    super(mensaje);
    this.status = estado;
  }
}

function calcularHuellaToken(token) {
  return createHash('sha256').update(token).digest();
}

function direccionCorreo(valor) {
  const email = typeof valor === 'string' ? valor.trim().toLowerCase() : '';
  return email.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) ? email : null;
}

function esContrasenaValida(contrasena) {
  const longitud = [...contrasena].length;
  return longitud >= 8 && longitud <= 64;
}

function credenciales(cuerpoSolicitud) {
  const email = direccionCorreo(cuerpoSolicitud?.email);
  const contrasena = typeof cuerpoSolicitud?.password === 'string' ? cuerpoSolicitud.password : '';
  if (!email || !esContrasenaValida(contrasena)) {
    throw new ErrorAutenticacion(400, 'Introduce un correo válido y una contraseña de entre 8 y 64 caracteres.');
  }
  return { email, password: contrasena };
}

async function calcularHuellaContrasena(contrasena) {
  const sal = randomBytes(16);
  const hash = await derivarClave(contrasena, sal, 64, opcionesScrypt);
  return sal.toString('hex') + ':' + hash.toString('hex');
}

async function verificarContrasena(contrasena, hash) {
  const [sal, hashGuardado] = hash?.split(':') ?? ['0'.repeat(32), '0'.repeat(128)];
  const hashCalculado = await derivarClave(contrasena, Buffer.from(sal, 'hex'), 64, opcionesScrypt);
  return timingSafeEqual(hashCalculado, Buffer.from(hashGuardado, 'hex'));
}

async function crearSesion(conexion, usuario, remember, tokenAnterior) {
  const token = randomBytes(32).toString('hex');
  const duracionMaxima = (remember ? 30 * 24 : 12) * 60 * 60 * 1000;
  const venceEn = new Date(Date.now() + duracionMaxima);
  await conexion.execute(
    'INSERT INTO sessions (token_hash, user_id, expires_at) VALUES (?, ?, ?)',
    [calcularHuellaToken(token), usuario.id, venceEn]
  );
  await eliminarSesion(tokenAnterior, conexion);
  return { user: usuario, token, maxAge: remember ? duracionMaxima : undefined };
}

async function conTransaccion(operation) {
  const grupoConexiones = obtenerGrupoConexiones();
  await grupoConexiones.execute('DELETE FROM sessions WHERE expires_at <= UTC_TIMESTAMP() ORDER BY expires_at LIMIT 100');
  const conexion = await grupoConexiones.getConnection();
  try {
    await conexion.beginTransaction();
    const resultado = await operation(conexion);
    await conexion.commit();
    return resultado;
  } catch (error) {
    await conexion.rollback();
    throw error;
  } finally {
    conexion.release();
  }
}

export async function registrarCuenta(cuerpoSolicitud, tokenAnterior) {
  const { email, password: contrasena } = credenciales(cuerpoSolicitud);
  const nombre = typeof cuerpoSolicitud.name === 'string' ? cuerpoSolicitud.name.trim() : '';
  if ([...nombre].length < 2 || [...nombre].length > 120) {
    throw new ErrorAutenticacion(400, 'Introduce un nombre de entre 2 y 120 caracteres.');
  }

  const hash = await calcularHuellaContrasena(contrasena);
  return conTransaccion(async (conexion) => {
    let resultado;
    try {
      [resultado] = await conexion.execute(
        'INSERT INTO users (name, email, password_hash) VALUES (?, ?, ?)',
        [nombre, email, hash]
      );
    } catch (error) {
      if (error.code === 'ER_DUP_ENTRY') {
        throw new ErrorAutenticacion(409, 'Ya existe una cuenta con ese correo.');
      }
      throw error;
    }
    return crearSesion(conexion, { id: resultado.insertId, name: nombre, email }, false, tokenAnterior);
  });
}

export async function iniciarSesion(cuerpoSolicitud, tokenAnterior) {
  const { email, password: contrasena } = credenciales(cuerpoSolicitud);
  const [[cuenta]] = await obtenerGrupoConexiones().execute(
    'SELECT id, password_hash FROM users WHERE email = ? AND is_active = TRUE',
    [email]
  );
  if (!await verificarContrasena(contrasena, cuenta?.password_hash) || !cuenta) {
    throw new ErrorAutenticacion(401, 'El correo o la contraseña no son correctos.');
  }
  const { id } = cuenta;
  return conTransaccion(async (conexion) => {
    const [[actual]] = await conexion.execute(
      'SELECT id, name, email, nick, CAST(fecha_nacimiento AS CHAR) AS fechaNacimiento, password_hash ' +
      'FROM users WHERE id = ? AND is_active = TRUE FOR UPDATE', [id]
    );
    if (actual?.password_hash !== cuenta.password_hash) {
      throw new ErrorAutenticacion(401, 'El correo o la contraseña no son correctos.');
    }
    const { password_hash, ...usuario } = actual;
    return crearSesion(conexion, usuario, cuerpoSolicitud.remember === true, tokenAnterior);
  });
}

export async function obtenerUsuarioSesion(token) {
  if (!patronToken.test(token)) return null;
  const [[usuario]] = await obtenerGrupoConexiones().execute(
    'SELECT u.id, u.name, u.email, u.nick, CAST(u.fecha_nacimiento AS CHAR) AS fechaNacimiento ' +
    'FROM sessions s JOIN users u ON u.id = s.user_id ' +
    'WHERE s.token_hash = ? AND s.expires_at > UTC_TIMESTAMP() AND u.is_active = TRUE',
    [calcularHuellaToken(token)]
  );
  return usuario ?? null;
}

function validarFechaNacimiento(fecha) {
  if (fecha === '') return null;
  if (typeof fecha === 'string' && /^[1-9]\d{3}-\d{2}-\d{2}$/.test(fecha)) {
    const dia = new Date(fecha + 'T00:00:00Z');
    if (!Number.isNaN(dia.getTime()) && dia.toISOString().slice(0, 10) === fecha && dia <= new Date()) {
      return fecha;
    }
  }
  throw new ErrorAutenticacion(400, 'Ingresa una fecha de nacimiento válida que no sea futura.');
}

export async function actualizarCuenta(usuario, datos, token) {
  const nombre = typeof datos?.name === 'string' ? datos.name.trim() : '';
  if ([...nombre].length < 2 || [...nombre].length > 120) {
    throw new ErrorAutenticacion(400, 'Ingresa un nombre de entre 2 y 120 caracteres.');
  }

  const entradaNick = datos.nick ?? '';
  if (typeof entradaNick !== 'string' || [...entradaNick.trim()].length > 40) {
    throw new ErrorAutenticacion(400, 'El nick admite un máximo de 40 caracteres.');
  }
  const nickIngresado = entradaNick.trim() || null;
  const fechaIngresada = validarFechaNacimiento(datos.fechaNacimiento ?? '');
  const { contrasenaActual = '', contrasenaNueva = '', confirmarContrasena = '' } = datos;
  const cambiarContrasena = [contrasenaActual, contrasenaNueva, confirmarContrasena].some(valor => valor !== '');
  if (cambiarContrasena) {
    if (typeof contrasenaActual !== 'string' || !esContrasenaValida(contrasenaActual)) {
      throw new ErrorAutenticacion(400, 'Ingresa tu contraseña actual.');
    }
    if (typeof contrasenaNueva !== 'string' || !esContrasenaValida(contrasenaNueva)) {
      throw new ErrorAutenticacion(400, 'Ingresa una contraseña nueva de entre 8 y 64 caracteres.');
    }
    if (contrasenaNueva !== confirmarContrasena) {
      throw new ErrorAutenticacion(400, 'Las contraseñas nuevas no coinciden.');
    }
  }

  return conTransaccion(async conexion => {
    const [[cuenta]] = await conexion.execute(
      'SELECT email, nick, CAST(fecha_nacimiento AS CHAR) AS fechaNacimiento, password_hash ' +
      'FROM users WHERE id = ? AND is_active = TRUE FOR UPDATE', [usuario.id]
    );
    const huellaSesion = calcularHuellaToken(token);
    const [[sesion]] = await conexion.execute(
      'SELECT user_id FROM sessions WHERE token_hash = ? AND user_id = ? AND expires_at > UTC_TIMESTAMP() FOR UPDATE',
      [huellaSesion, usuario.id]
    );
    if (!cuenta || !sesion) throw new ErrorAutenticacion(401, 'Inicia sesión para acceder a tu perfil.');

    const nick = datos.nick === undefined ? cuenta.nick : nickIngresado;
    const fechaNacimiento = datos.fechaNacimiento === undefined ? cuenta.fechaNacimiento : fechaIngresada;
    let hash = cuenta.password_hash;
    if (cambiarContrasena) {
      if (!await verificarContrasena(contrasenaActual, hash)) {
        throw new ErrorAutenticacion(400, 'La contraseña actual no es correcta.');
      }
      hash = await calcularHuellaContrasena(contrasenaNueva);
      await conexion.execute('DELETE FROM password_resets WHERE user_id = ?', [usuario.id]);
      await conexion.execute('DELETE FROM sessions WHERE user_id = ? AND token_hash <> ?', [usuario.id, huellaSesion]);
    }
    await conexion.execute(
      'UPDATE users SET name = ?, nick = ?, fecha_nacimiento = ?, password_hash = ? WHERE id = ?',
      [nombre, nick, fechaNacimiento, hash, usuario.id]
    );
    return { id: usuario.id, name: nombre, email: cuenta.email, nick, fechaNacimiento };
  });
}

export async function eliminarSesion(token, conexion) {
  if (!patronToken.test(token)) return;
  await (conexion ?? obtenerGrupoConexiones()).execute('DELETE FROM sessions WHERE token_hash = ?', [calcularHuellaToken(token)]);
}

export async function eliminarCuenta(usuarioId, datos, token) {
  const clave = typeof datos?.contrasenaActual === 'string' ? datos.contrasenaActual : '';
  if (!esContrasenaValida(clave)) throw new ErrorAutenticacion(400, 'Ingresa tu contraseña actual.');
  if (!patronToken.test(token)) throw new ErrorAutenticacion(401, 'Inicia sesión para acceder a tu perfil.');

  await conTransaccion(async conexion => {
    const [[cuenta]] = await conexion.execute(
      'SELECT password_hash FROM users WHERE id = ? AND is_active = TRUE FOR UPDATE', [usuarioId],
    );
    const [[sesion]] = await conexion.execute(
      'SELECT user_id FROM sessions WHERE token_hash = ? AND user_id = ? AND expires_at > UTC_TIMESTAMP() FOR UPDATE',
      [calcularHuellaToken(token), usuarioId],
    );
    if (!cuenta || !sesion) throw new ErrorAutenticacion(401, 'Inicia sesión para acceder a tu perfil.');
    if (!await verificarContrasena(clave, cuenta.password_hash)) {
      throw new ErrorAutenticacion(400, 'La contraseña actual no es correcta.');
    }

    await conexion.execute('UPDATE corebyte_pedidos SET usuario_id = NULL WHERE usuario_id = ?', [usuarioId]);
    await conexion.execute('DELETE FROM users WHERE id = ?', [usuarioId]);
  });
}

export async function generarRestablecimiento(cuerpoSolicitud) {
  const email = direccionCorreo(cuerpoSolicitud?.email);
  if (!email) return null;

  return conTransaccion(async (conexion) => {
    const [[usuario]] = await conexion.execute('SELECT id FROM users WHERE email = ? AND is_active = TRUE FOR UPDATE', [email]);
    if (!usuario) return null;

    const [[recent]] = await conexion.execute(
      'SELECT user_id FROM password_resets WHERE user_id = ? AND requested_at > UTC_TIMESTAMP() - INTERVAL 1 MINUTE',
      [usuario.id]
    );
    if (recent) return null;

    const token = randomBytes(32).toString('hex');
    await conexion.execute('DELETE FROM password_resets WHERE user_id = ?', [usuario.id]);
    await conexion.execute(
      'INSERT INTO password_resets (user_id, token_hash, requested_at, expires_at) ' +
      'VALUES (?, ?, UTC_TIMESTAMP(), UTC_TIMESTAMP() + INTERVAL 30 MINUTE)',
      [usuario.id, calcularHuellaToken(token)]
    );
    return { userId: usuario.id, email, token };
  });
}

export async function descartarRestablecimiento(idUsuario, token) {
  await obtenerGrupoConexiones().execute('DELETE FROM password_resets WHERE user_id = ? AND token_hash = ?', [idUsuario, calcularHuellaToken(token)]);
}

export async function restablecerContrasena(cuerpoSolicitud) {
  const token = typeof cuerpoSolicitud?.token === 'string' ? cuerpoSolicitud.token : '';
  const enlaceInvalido = () => new ErrorAutenticacion(400, 'El enlace ha caducado, ya se usó o no es válido. Solicita uno nuevo.');
  if (!patronToken.test(token)) throw enlaceInvalido();
  const contrasena = typeof cuerpoSolicitud?.password === 'string' ? cuerpoSolicitud.password : '';
  if (!esContrasenaValida(contrasena)) {
    throw new ErrorAutenticacion(400, 'Introduce una contraseña de entre 8 y 64 caracteres.');
  }

  const huella = calcularHuellaToken(token);
  const [[solicitudHttp]] = await obtenerGrupoConexiones().execute(
    'SELECT user_id FROM password_resets WHERE token_hash = ? AND expires_at > UTC_TIMESTAMP()', [huella]
  );
  if (!solicitudHttp) throw enlaceInvalido();

  const hash = await calcularHuellaContrasena(contrasena);
  await conTransaccion(async (conexion) => {
    const [[usuario]] = await conexion.execute('SELECT id FROM users WHERE id = ? AND is_active = TRUE FOR UPDATE', [solicitudHttp.user_id]);
    if (!usuario) throw enlaceInvalido();

    const [consumed] = await conexion.execute(
      'DELETE FROM password_resets WHERE user_id = ? AND token_hash = ? AND expires_at > UTC_TIMESTAMP()',
      [usuario.id, huella]
    );
    if (consumed.affectedRows !== 1) throw enlaceInvalido();

    await conexion.execute('UPDATE users SET password_hash = ? WHERE id = ?', [hash, usuario.id]);
    await conexion.execute('DELETE FROM sessions WHERE user_id = ?', [usuario.id]);
  });
}
