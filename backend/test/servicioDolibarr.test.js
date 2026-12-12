import assert from 'node:assert/strict';
import http from 'node:http';
import { after, before, test } from 'node:test';
import { comprobarDolibarr, obtenerProducto, obtenerImagenProducto, listarProductos } from '../src/servicios/servicioDolibarr.js';

let servidor;
let modo = 'ok';
let redirects = 0;
const originalUrl = process.env.DOLIBARR_API_URL;
const originalKey = process.env.DOLIBARR_API_KEY;
const picture = Buffer.alloc(400_000, 127);
const producto = {
  id: '1', ref: 'DEMO-01-001', label: 'Producto de prueba',
  price_ttc: '121', stock_reel: '12', status: '1', type: '0',
  array_options: { options_ficha_producto_tecnica: 'Resolución: 1920 × 1080\r\nLínea sin etiqueta\r\nFormato: 16:9\r\nVacío:' },
};
const categoriaPadre = { id: '8', label: 'Componentes para PC', fk_parent: 0 };
const subcategoria = { id: '9', label: 'Tarjetas Gráficas RTX / Radeon', fk_parent: 8 };
const categoriaEquipos = { id: '39', label: 'Categoría renombrada', ref_ext: 'bituno-ordenadores-completos' };
const categoriaOrdenadores = { id: '40', label: 'Ordenadores y Portátiles', fk_parent: 0 };
const equipo = {
  ...producto, id: '2', ref: 'EQUIPO-001',
  array_options: {
    options_ficha_equipo_resumen: 'Sobremesa para jugar',
    options_ficha_equipo_detalle: '[Rendimiento]\r\n* Procesador: Ryzen 5\r\nRAM: 32 GB',
    options_ficha_equipo_fuente: 'http://example.test/guia',
  },
};

before(async () => {
  servidor = http.createServer((peticion, respuestaHttp) => {
    assert.equal(peticion.headers.dolapikey, 'local-test-key');
    respuestaHttp.setHeader('Connection', 'close');
    if (peticion.url.startsWith('/redirect-target')) redirects++;
    if (modo === 'auth') { respuestaHttp.writeHead(403); return respuestaHttp.end('{}'); }
    if (modo === 'redirect') { respuestaHttp.writeHead(302, { Location: '/redirect-target' }); return respuestaHttp.end(); }
    if (modo === 'invalid-json') return respuestaHttp.end('<html>Error PHP</html>');
    if (modo === 'disconnect') return peticion.socket.destroy();
    respuestaHttp.setHeader('Content-Type', 'application/json');
    const url = new URL(peticion.url, 'http://localhost');
    const ruta = url.pathname;
    if (ruta === '/products') {
      const datosRecibidos = modo !== 'equipos' ? [producto] : url.searchParams.has('category') ? [equipo] : [producto, equipo];
      return respuestaHttp.end(JSON.stringify({ data: datosRecibidos, pagination: { page: 0, page_count: 1 } }));
    }
    if (ruta === '/products/1') return respuestaHttp.end(JSON.stringify(producto));
    if (ruta === '/products/2') return respuestaHttp.end(JSON.stringify(equipo));
    if (ruta === '/categories') {
      const categorias = [categoriaPadre, subcategoria];
      if (modo === 'equipos') categorias.push(categoriaEquipos, categoriaOrdenadores);
      return respuestaHttp.end(JSON.stringify(categorias));
    }
    if (ruta === '/products/1/categories') return respuestaHttp.end(JSON.stringify([subcategoria]));
    if (ruta === '/products/2/categories') return respuestaHttp.end(JSON.stringify([categoriaEquipos, categoriaOrdenadores]));
    if (ruta === '/documents') return respuestaHttp.end(JSON.stringify([{ name: 'photo.jpg', relativename: 'produit/DEMO-01-001/photo.jpg' }]));
    if (ruta === '/documents/download') return respuestaHttp.end(JSON.stringify({ 'content-type': 'image/jpeg', encoding: 'base64', content: picture.toString('base64') }));
    respuestaHttp.writeHead(404); respuestaHttp.end('{}');
  });
  await new Promise(resolve => servidor.listen(0, '127.0.0.1', resolve));
  process.env.DOLIBARR_API_URL = `http://127.0.0.1:${servidor.address().port}`;
  process.env.DOLIBARR_API_KEY = 'local-test-key';
});

after(async () => {
  if (originalUrl === undefined) delete process.env.DOLIBARR_API_URL; else process.env.DOLIBARR_API_URL = originalUrl;
  if (originalKey === undefined) delete process.env.DOLIBARR_API_KEY; else process.env.DOLIBARR_API_KEY = originalKey;
  await new Promise(resolve => servidor.close(resolve));
});

test('descarga imágenes grandes en paralelo aunque el servidor cierre cada conexión', async () => {
  modo = 'ok';
  for (let batch = 0; batch < 5; batch++) {
    const images = await Promise.all([obtenerImagenProducto('1'), obtenerImagenProducto('1')]);
    for (const imagen of images) {
      assert.equal(imagen.type, 'image/jpeg');
      assert.deepEqual(imagen.bytes, picture);
    }
  }
  await comprobarDolibarr();
});

test('usa las categorías asignadas en Dolibarr para clasificar el producto en la tienda', async () => {
  const [producto] = await listarProductos();
  for (const resultado of [producto, await obtenerProducto('1')]) {
    assert.equal(resultado.category, categoriaPadre.label);
    assert.equal(resultado.subcategory, subcategoria.label);
    assert.deepEqual(resultado.specs, [
      { label: 'Resolución', value: '1920 × 1080' },
      { label: 'Formato', value: '16:9' },
    ]);
  }
});

test('activa la ficha por referencia de categoría y conserva la categoría comercial', async () => {
  modo = 'equipos';
  try {
    const [componente, ordenador] = await listarProductos();
    assert.equal(componente.fichaEquipo, undefined);
    for (const resultado of [ordenador, await obtenerProducto('2')]) {
      assert.equal(resultado.category, categoriaOrdenadores.label);
      assert.equal(resultado.fichaEquipo.resumen, 'Sobremesa para jugar');
      assert.deepEqual(resultado.highlights, ['Ryzen 5']);
      assert.equal(resultado.fichaEquipo.grupos[0].filas.length, 2);
      assert.equal(resultado.fichaEquipo.fuente, '');
    }
  } finally {
    modo = 'ok';
  }
});

test('informa errores de permisos y protege la clave', async () => {
  modo = 'auth';
  await assert.rejects(comprobarDolibarr(), error => error.status === 502 && !error.message.includes('local-test-key'));
});

test('rechaza respuestas en otros formatos y sigue atendiendo solicitudes', async () => {
  modo = 'invalid-json';
  await assert.rejects(comprobarDolibarr(), error => error.status === 502 && error.message.includes('JSON'));
  modo = 'ok';
  await comprobarDolibarr();
});

test('bloquea redirecciones que llevan la clave de Dolibarr', async () => {
  modo = 'redirect';
  await assert.rejects(comprobarDolibarr(), error => error.status === 502);
  assert.equal(redirects, 0);
});

test('maneja una desconexión del servidor y mantiene el proceso activo', async () => {
  modo = 'disconnect';
  await assert.rejects(comprobarDolibarr(), error => error.status === 503);
  modo = 'ok';
  await comprobarDolibarr();
});
