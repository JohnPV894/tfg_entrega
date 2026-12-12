import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import express from 'express';
import cors from 'cors';
import rutasProductos from './rutas/rutasProductos.js';
import crearRutasAutenticacion from './rutas/rutasAutenticacion.js';
import { servirFichaCompartible } from './controladores/vistaPreviaProducto.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const carpetaWebCompilada = path.resolve(__dirname, '../../frontend/dist');
const archivoInicioWeb = path.join(carpetaWebCompilada, 'index.html');
const hayCompilacionWeb = fs.existsSync(archivoInicioWeb);

const aplicacion = express();
if (process.env.COREBYTE_TRUST_PROXY === 'loopback') aplicacion.set('trust proxy', 'loopback');

const origenesPermitidos = (process.env.CLIENT_ORIGIN || 'http://localhost:5173')
  .split(',')
  .map((origen) => origen.trim());

aplicacion.use(
  cors({
    origin: origenesPermitidos,
    credentials: true,
  })
);
aplicacion.use(express.json());

aplicacion.use('/api/auth', crearRutasAutenticacion(origenesPermitidos));
aplicacion.use('/api', rutasProductos);

aplicacion.get('/api/datos-legales', async (_req, respuestaHttp, siguiente) => {
  respuestaHttp.set('Cache-Control', 'no-store');
  try {
    const url = new URL('../custom/corebytegestion/datos_legales.php', process.env.DOLIBARR_API_URL);
    const respuesta = await fetch(url, { signal: AbortSignal.timeout(5000) });
    if (!respuesta.ok) throw new Error('Dolibarr no pudo entregar los datos legales.');
    respuestaHttp.json(await respuesta.json());
  } catch (error) {
    siguiente(error);
  }
});

aplicacion.use('/api', (_req, respuestaHttp) => {
  respuestaHttp.status(404).json({
    error: 'Ruta no encontrada',
    message: 'El endpoint solicitado no existe en esta API.',
  });
});

if (process.env.COREBYTE_FOTOS_LOCALES === '1') {
  const carpetaFotos = path.resolve(__dirname, '../../frontend/public/images/fotos-catalogo-prueba');
  aplicacion.use('/images/fotos-catalogo-prueba', express.static(carpetaFotos));
  aplicacion.use('/images/fotos-catalogo-prueba', (_req, respuestaHttp) => respuestaHttp.status(404).end());
}

if (hayCompilacionWeb) {
  aplicacion.use(express.static(carpetaWebCompilada));

  aplicacion.get('/producto/:id', servirFichaCompartible(archivoInicioWeb));

  aplicacion.get('*', (_req, respuestaHttp) => {
    respuestaHttp.sendFile(archivoInicioWeb);
  });
} else {
  aplicacion.get('/', (_req, respuestaHttp) => {
    respuestaHttp.json({
      service: 'BitUno API',
      endpoints: ['/api/health', '/api/products', '/api/products/:id'],
    });
  });

  aplicacion.use((_req, respuestaHttp) => {
    respuestaHttp.status(404).json({
      error: 'Ruta no encontrada',
      message: 'El recurso solicitado no existe en este servidor.',
    });
  });
}

aplicacion.use((err, _req, respuestaHttp, _next) => {
  console.error('Error inesperado en el servidor:', err.message);
  respuestaHttp.status(500).json({
    error: 'Error interno del servidor',
    message: 'Ha ocurrido un error inesperado al procesar la solicitud.',
  });
});

export default aplicacion;
