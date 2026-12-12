import { createCipheriv, createDecipheriv, randomBytes } from 'node:crypto';
import { obtenerGrupoConexiones } from '../configuracion/baseDeDatos.js';
import { ErrorAutenticacion } from './servicioAutenticacion.js';

const terminaciones = new Map([['visa', '4242'], ['mastercard', '4444']]);

function clavePago() {
  const clave = Buffer.from(process.env.CLAVE_PAGO ?? '', 'base64');
  if (clave.length !== 32) throw new Error('Configura CLAVE_PAGO en el servidor.');
  return clave;
}

export async function leerTarjeta(id) {
  const [[fila]] = await obtenerGrupoConexiones().execute(
    'SELECT contenido FROM corebyte_metodos_pago WHERE usuario_id = ?', [id]);
  if (!fila) return null;
  const datos = fila.contenido;
  const lector = createDecipheriv('aes-256-gcm', clavePago(), datos.subarray(0, 12));
  lector.setAAD(Buffer.from(String(id)));
  lector.setAuthTag(datos.subarray(12, 28));
  return JSON.parse(Buffer.concat([lector.update(datos.subarray(28)), lector.final()]).toString());
}

export async function guardarTarjeta(id, datos) {
  const base = obtenerGrupoConexiones();
  if (datos?.quitar === true) {
    await base.execute('DELETE FROM corebyte_metodos_pago WHERE usuario_id = ?', [id]);
    return null;
  }
  const { marca, vencimiento, titular } = datos ?? {};
  const hoy = new Date();
  if (Object.keys(datos ?? {}).some(campo => !['marca', 'titular', 'vencimiento'].includes(campo))) {
    throw new ErrorAutenticacion(400, 'Usa solo los datos de la tarjeta de prueba.');
  }
  if (typeof vencimiento !== 'string' || !/^(0[1-9]|1[0-2])\/\d{2}$/.test(vencimiento)
      || new Date(2000 + Number(vencimiento.slice(3)), Number(vencimiento.slice(0, 2)), 1) <= hoy) {
    throw new ErrorAutenticacion(400, 'Ingresa un vencimiento vigente en formato MM/AA.');
  }
  if (!terminaciones.has(marca) || typeof titular !== 'string' || !/^[\p{L}\p{M} .’'-]{2,80}$/u.test(titular.trim()) || !/\p{L}/u.test(titular)) {
    throw new ErrorAutenticacion(400, 'Revisa la marca y el titular de la tarjeta.');
  }
  const tarjeta = { marca, titular: titular.trim(), vencimiento, ultimosDigitos: terminaciones.get(marca) };
  const vector = randomBytes(12);
  const cifrador = createCipheriv('aes-256-gcm', clavePago(), vector);
  cifrador.setAAD(Buffer.from(String(id)));
  const cifrado = Buffer.concat([cifrador.update(JSON.stringify(tarjeta)), cifrador.final()]);
  const contenido = Buffer.concat([vector, cifrador.getAuthTag(), cifrado]);
  await base.execute(
    'INSERT INTO corebyte_metodos_pago (usuario_id, contenido) VALUES (?, ?) ON DUPLICATE KEY UPDATE contenido = ?',
    [id, contenido, contenido]);
  return tarjeta;
}
