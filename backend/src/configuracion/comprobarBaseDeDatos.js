import 'dotenv/config';
import { cerrarGrupoConexiones, obtenerGrupoConexiones } from './baseDeDatos.js';

try {
  const [[row]] = await obtenerGrupoConexiones().execute('SELECT DATABASE() AS name');
  console.log('Conexión MySQL verificada con la base ' + row.name + '.');
} catch (error) {
  console.error('Error al conectar con la base de BitUno: ' + error.message);
  process.exitCode = 1;
} finally {
  await cerrarGrupoConexiones();
}
