import { readFileSync } from 'node:fs';
import mysql from 'mysql2/promise';

let grupoConexiones;

export function obtenerGrupoConexiones() {
  if (grupoConexiones) return grupoConexiones;

  const { DB_HOST, DB_PORT = '3306', DB_NAME, DB_USER, DB_PASSWORD } = process.env;
  const port = Number(DB_PORT);

  if (!DB_HOST || !DB_NAME || !DB_USER || !DB_PASSWORD) {
    throw new Error('Configura DB_HOST, DB_NAME, DB_USER y DB_PASSWORD en backend/.env.');
  }
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('DB_PORT debe ser un número de puerto válido.');
  }

  const archivoClave = process.env.DB_SERVER_PUBLIC_KEY_FILE;
  const clavePublicaServidor = archivoClave ? readFileSync(archivoClave, 'utf8') : undefined;

  grupoConexiones = mysql.createPool({
    serverPublicKey: clavePublicaServidor,
    host: DB_HOST,
    port,
    database: DB_NAME,
    user: DB_USER,
    password: DB_PASSWORD,
    charset: 'utf8mb4',
    timezone: 'Z',
    connectTimeout: 5000,
    connectionLimit: 5,
    queueLimit: 20,
  });

  return grupoConexiones;
}

export async function cerrarGrupoConexiones() {
  if (!grupoConexiones) return;

  await grupoConexiones.end();
  grupoConexiones = undefined;
}
