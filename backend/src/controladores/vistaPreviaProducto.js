import { readFile } from 'node:fs/promises';
import { isIP } from 'node:net';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';
import { obtenerProducto, obtenerImagenProducto, esIdProducto } from '../servicios/servicioDolibarr.js';

const archivosPublicos = new URL('../../../frontend/public/', import.meta.url);
const logo = fileURLToPath(new URL('images/bituno-logo.png', archivosPublicos));
const ladoMiniatura = 640;

export function urlPublicaProducto(id) {
  const configuracion = process.env.COREBYTE_PUBLIC_URL ?? '';
  if (!URL.canParse(configuracion)) return null;

  const sitio = new URL(configuracion);
  if (sitio.protocol !== 'https:' || !sitio.hostname.includes('.') ||
    /\.(?:localhost|local|test|invalid)\.?$/i.test(sitio.hostname) || isIP(sitio.hostname)) {
    return null;
  }
  return new URL(`/producto/${id}`, sitio.origin);
}

function escaparHtml(valor) {
  return valor.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;').replaceAll("'", '&#39;');
}

function descripcionBreve(producto) {
  const texto = (producto.fichaEquipo?.resumen || producto.description || '').replace(/<[^>]*>/g, ' ')
    .replace(/Precio (?:sin IVA y stock de ejemplo|de demostración)\./gi, '')
    .replace(/\s+/g, ' ').trim();
  if (!texto) return 'Consulta el precio y la disponibilidad en BitUno.';
  if (texto.length <= 110) return texto;
  return texto.slice(0, 111).replace(/\s+\S*$/, '').slice(0, 110).trimEnd() + '…';
}

function agregarMetadatos(html, producto, enlace) {
  const imagen = new URL(`/api/products/${producto.id}/miniatura`, enlace);
  const propiedades = {
    'og:type': 'website',
    'og:site_name': 'BitUno',
    'og:title': producto.name,
    'og:description': descripcionBreve(producto),
    'og:url': enlace.href,
    'og:image': imagen.href,
    'og:image:type': 'image/jpeg',
    'og:image:width': String(ladoMiniatura),
    'og:image:height': String(ladoMiniatura),
    'og:image:alt': `Imagen de ${producto.name} en BitUno`,
  };
  const etiquetas = Object.entries(propiedades).map(([nombre, valor]) =>
    `<meta property="${nombre}" content="${escaparHtml(valor)}" />`);
  const encabezado = [
    `<title>${escaparHtml(producto.name)} | BitUno</title>`,
    ...etiquetas,
  ].join('\n    ');
  return html.replace(/<title>[^<]*<\/title>/, () => encabezado);
}

export function servirFichaCompartible(archivoHtml) {
  return async (peticion, respuestaHttp, siguiente) => {
    const { id } = peticion.params;
    const enlace = esIdProducto(id) && urlPublicaProducto(id);
    if (!enlace) return siguiente();

    try {
      const producto = await obtenerProducto(id);
      if (!producto) return respuestaHttp.status(404).sendFile(archivoHtml);

      const html = await readFile(archivoHtml, 'utf8');
      return respuestaHttp.type('html').send(agregarMetadatos(html, producto, enlace));
    } catch (error) {
      console.error('Error al preparar la vista previa del producto:', error.message);
      return siguiente();
    }
  };
}

function crearMiniatura(archivo) {
  return sharp(archivo).rotate()
    .flatten({ background: '#ffffff' })
    .resize(ladoMiniatura, ladoMiniatura, { fit: 'contain', background: '#ffffff' })
    .jpeg({ quality: 82, mozjpeg: true, progressive: false })
    .toBuffer();
}

export async function servirMiniaturaProducto(peticion, respuestaHttp, siguiente) {
  const { id } = peticion.params;
  if (!esIdProducto(id)) return respuestaHttp.status(404).end();

  try {
    const foto = await obtenerImagenProducto(id);
    const archivo = foto?.rutaLocal
      ? fileURLToPath(new URL(foto.rutaLocal.slice(1), archivosPublicos))
      : foto?.bytes;
    let miniatura;

    if (archivo) {
      try {
        miniatura = await crearMiniatura(archivo);
      } catch (error) {
        console.error('Error al procesar la foto del producto:', error.message);
      }
    }

    if (!miniatura) miniatura = await crearMiniatura(logo);
    return respuestaHttp.set('Cache-Control', 'public, max-age=300')
      .set('X-Content-Type-Options', 'nosniff')
      .type('jpeg').send(miniatura);
  } catch (error) {
    return siguiente(error);
  }
}
