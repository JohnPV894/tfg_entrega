import http from 'node:http';
import https from 'node:https';
import { fotoLocalProducto } from './fotosCatalogo.js';

const tamanoPagina = 100;
const filtroTienda = '(t.tosell:=:1) and (t.fk_product_type:=:0)';
const tiposImagen = new Set(['image/jpeg', 'image/png', 'image/webp', 'image/gif']);
const referenciaCategoriaEquipos = 'bituno-ordenadores-completos';

function esCategoriaEquipos(categoria) {
  return categoria.ref_ext === referenciaCategoriaEquipos;
}

function leerEspecificacionesProducto(valor) {
  const especificaciones = new Map();
  for (const linea of String(valor ?? '').split(/\r?\n/)) {
    const separador = linea.indexOf(':');
    if (separador < 1) continue;
    const etiqueta = linea.slice(0, separador).trim();
    const dato = linea.slice(separador + 1).trim();
    if (etiqueta && dato) especificaciones.set(etiqueta, { label: etiqueta, value: dato });
  }
  return [...especificaciones.values()];
}

function leerFichaEquipo(opciones) {
  const grupos = [];
  const destacados = [];
  let grupo;
  for (const linea of String(opciones.options_ficha_equipo_detalle ?? '').split(/\r?\n/)) {
    const titulo = linea.trim().match(/^\[([^\[\]]+)\]$/)?.[1].trim();
    if (titulo) {
      grupo = { titulo, filas: [] };
      grupos.push(grupo);
      continue;
    }
    const campo = linea.match(/^\s*(\*\s*)?([^:*]+):\s*(\S.*)$/);
    if (!grupo || !campo) continue;
    const etiqueta = campo[2].trim();
    const valor = campo[3].trim();
    if (!etiqueta) continue;
    const fila = { etiqueta, valor };
    grupo.filas.push(fila);
    if (campo[1]) destacados.push(fila);
  }
  let fuente = String(opciones.options_ficha_equipo_fuente ?? '').trim();
  if (!URL.canParse(fuente) || new URL(fuente).protocol !== 'https:') fuente = '';
  return {
    resumen: String(opciones.options_ficha_equipo_resumen ?? '').trim(),
    nota: String(opciones.options_ficha_equipo_nota ?? '').trim(),
    fuente,
    grupos: grupos.filter(({ filas }) => filas.length),
    destacados: destacados.slice(0, 4),
  };
}

export class ErrorDolibarr extends Error {
  constructor(mensaje, estado = 502) {
    super(mensaje);
    this.status = estado;
  }
}

// Lee el cuerpo completo antes de procesarlo. El servidor local de PHP de Dolibarr
// cierra la conexión después de cada respuesta. El analizador de fetch puede fallar
// cuando se descargan varias imágenes en base64 al mismo tiempo.
function leerRespuesta(url, clave, senal) {
  return new Promise((resolve, reject) => {
    const transporte = url.protocol === 'https:' ? https : http;
    const peticion = transporte.get(url, {
      headers: { DOLAPIKEY: clave, Accept: 'application/json' },
      agent: false,
      signal: senal,
    }, (respuesta) => {
      const fragmentos = [];
      respuesta.on('data', (chunk) => fragmentos.push(chunk));
      respuesta.on('error', reject);
      respuesta.on('end', () => resolve({
        status: respuesta.statusCode,
        body: Buffer.concat(fragmentos).toString('utf8'),
      }));
    });
    peticion.on('error', reject);
  });
}

async function solicitudHttp(rutaApi, parametros = {}, { allowNotFound = false } = {}) {
  const base = process.env.DOLIBARR_API_URL?.trim();
  const clave = process.env.DOLIBARR_API_KEY?.trim();

  if (!base || !clave) {
    throw new ErrorDolibarr('Configura DOLIBARR_API_URL y DOLIBARR_API_KEY en backend/.env.', 503);
  }

  let url;
  try {
    url = new URL(base.replace(/\/+$/, '') + '/' + rutaApi);
    if (!['http:', 'https:'].includes(url.protocol)) throw new Error();
    url.search = new URLSearchParams(parametros).toString();
  } catch {
    throw new ErrorDolibarr('DOLIBARR_API_URL debe ser una URL HTTP o HTTPS válida.', 503);
  }

  const senal = AbortSignal.timeout(8000);
  try {
    const respuesta = await leerRespuesta(url, clave, senal);

    if (respuesta.status === 404 && allowNotFound) return null;
    if (respuesta.status === 401 || respuesta.status === 403) {
      throw new ErrorDolibarr('Revisa la clave de Dolibarr y los permisos de lectura del usuario.');
    }
    if (respuesta.status < 200 || respuesta.status >= 300) {
      throw new ErrorDolibarr('Dolibarr respondió con HTTP ' + respuesta.status + '.');
    }
    return JSON.parse(respuesta.body);
  } catch (error) {
    if (error instanceof ErrorDolibarr) throw error;
    if (senal.aborted) {
      throw new ErrorDolibarr('Dolibarr superó el tiempo de espera.', 504);
    }
    if (error instanceof SyntaxError) throw new ErrorDolibarr('Dolibarr devolvió una respuesta que no es JSON.');
    throw new ErrorDolibarr('No se pudo contactar con la API REST de Dolibarr.', 503);
  }
}

function convertirANumero(valor) {
  return valor == null || valor === '' ? null : Number(valor);
}

function estaHabilitado(valor) {
  return valor === true || valor === 1 || valor === '1';
}

function transformarProducto(raw, enCategoriaOfertas = false, esOrdenador = false) {
  const opciones = raw.array_options ?? {};
  // The imported catalogue stores brand and category path in its private note.
  // Copy only these two fields into the public response.
  const nota = String(raw.note_private ?? '');
  const marca = nota.match(/^Marca:[ \t]*(.+)$/m)?.[1].trim();
  const rutaCategoria = nota.match(/^Categoría:[ \t]*(.+)$/m)?.[1].trim();
  const [categoria, subcategoria] = rutaCategoria?.split(' / ') ?? [];
  const id = String(raw.id ?? raw.rowid ?? '');
  const precioVenta = convertirANumero(raw.price_ttc ?? raw.price);
  const existencias = convertirANumero(raw.stock_reel);

  if (!esIdProducto(id) || !raw.ref || !raw.label || !Number.isFinite(precioVenta)) {
    throw new ErrorDolibarr('Dolibarr devolvió un producto sin identificador, referencia, nombre o precio válido.');
  }
  if (!Number.isFinite(existencias)) {
    throw new ErrorDolibarr('Dolibarr no devolvió el stock. Revisa el permiso de lectura de existencias.');
  }

  const precioBase = Math.round(precioVenta * 100);
  const precioOferta = Math.round(convertirANumero(opciones.options_precio_oferta) * 100);
  const precioAnterior = Math.round(convertirANumero(opciones.options_old_price) * 100);
  const ofertaWeb = precioOferta > 0 && precioOferta < precioBase;
  const precioActual = ofertaWeb ? precioOferta : precioBase;
  const referencia = ofertaWeb ? precioBase : precioAnterior;
  const oldPrice = Number.isFinite(referencia) && referencia > precioActual ? referencia / 100 : null;
  const esDestacado = estaHabilitado(opciones.options_featured);
  const foto = fotoLocalProducto(raw.ref, raw.label);
  const fichaEquipo = esOrdenador ? leerFichaEquipo(opciones) : null;
  return {
    _id: id,
    id,
    sku: raw.ref,
    ref: raw.ref,
    name: raw.label,
    description: raw.description ?? '',
    price: precioActual / 100,
    oldPrice,
    brand: opciones.options_brand || marca || '',
    category: opciones.options_category || categoria || '',
    subcategory: opciones.options_subcategory || subcategoria || '',
    image: foto?.ruta ?? '/api/products/' + id + '/image',
    ...(foto?.orientativa && { imagenOrientativa: true }),
    stock: Math.max(0, existencias),
    featured: esDestacado,
    isFeatured: esDestacado,
    isOffer: enCategoriaOfertas || oldPrice !== null,
    rating: 0,
    reviewsCount: 0,
    specs: leerEspecificacionesProducto(opciones.options_ficha_producto_tecnica),
    highlights: fichaEquipo?.destacados.map(({ valor }) => valor) ?? [],
    ...(fichaEquipo && { fichaEquipo }),
    badge: '',
  };
}

export function esIdProducto(id) {
  return /^[1-9]\d{0,14}$/.test(id);
}

async function listarPagina(pagina, limit, categoryId = null) {
  const parametros = {
    limit, page: pagina, sortfield: 't.rowid', sortorder: 'ASC', pagination_data: 'true',
    includestockdata: 1, sqlfilters: filtroTienda,
  };
  if (categoryId !== null) {
    parametros.category = categoryId;
    parametros.mode = 1;
  }
  const resultado = await solicitudHttp('products', parametros);
  if (!Array.isArray(resultado?.data) || !Number.isSafeInteger(resultado.pagination?.page_count) ||
      resultado.pagination.page_count < 0 || Number(resultado.pagination.page) !== pagina) {
    throw new ErrorDolibarr('La respuesta paginada de Dolibarr no tiene el formato esperado.');
  }
  return resultado;
}

function normalizarEtiquetaCategoria(etiqueta) {
  return String(etiqueta ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').trim().toLocaleLowerCase('es');
}

async function listarCategorias() {
  const categorias = new Map();
  for (let pagina = 0; ; pagina += 1) {
    const lote = await solicitudHttp('categories', { type: 'product', limit: tamanoPagina, page: pagina });
    if (!Array.isArray(lote)) {
      throw new ErrorDolibarr('Dolibarr devolvió una lista de categorías inválida.');
    }
    for (const categoria of lote) categorias.set(String(categoria.id), categoria);
    if (lote.length < tamanoPagina) return categorias;
  }
}

async function leerCategoriasProducto(id) {
  const categorias = await solicitudHttp('products/' + id + '/categories');
  if (!Array.isArray(categorias)) {
    throw new ErrorDolibarr('Dolibarr devolvió una lista de categorías de producto inválida.');
  }
  return categorias;
}

function completarCategoria(producto, asignadas, categorias) {
  let rutaPrincipal = [];
  for (const asignada of asignadas) {
    if (esCategoriaEquipos(asignada)) continue;
    const ruta = [];
    const visitadas = new Set();
    let actual = asignada;
    while (actual?.label && !visitadas.has(String(actual.id))) {
      visitadas.add(String(actual.id));
      ruta.unshift(actual.label);
      actual = categorias.get(String(actual.fk_parent));
    }
    if (normalizarEtiquetaCategoria(ruta[0]) !== 'ofertas' && ruta.length > rutaPrincipal.length) {
      rutaPrincipal = ruta;
    }
  }
  const [categoria, subcategoria] = rutaPrincipal;
  producto.category = categoria || '';
  producto.subcategory ||= subcategoria || '';
}

async function listarIdsPorCategoria(categoryId) {
  if (!categoryId) return new Set();
  const ids = new Set();
  let pagina = 0;
  let totalPaginas;
  do {
    const resultado = await listarPagina(pagina, tamanoPagina, categoryId);
    for (const producto of resultado.data) {
      const id = String(producto.id ?? producto.rowid ?? '');
      if (esIdProducto(id)) ids.add(id);
    }
    totalPaginas = resultado.pagination.page_count;
    pagina += 1;
  } while (pagina < totalPaginas);
  return ids;
}

export async function comprobarDolibarr() {
  const { data: datosRecibidos } = await listarPagina(0, 1);
  if (datosRecibidos.length) transformarProducto(datosRecibidos[0]);
}

export async function listarProductos() {
  const categorias = await listarCategorias();
  const categoriaOfertas = [...categorias.values()].find(categoria => normalizarEtiquetaCategoria(categoria.label) === 'ofertas');
  const categoriaEquipos = [...categorias.values()].find(esCategoriaEquipos);
  const [offerProductIds, idsEquipos] = await Promise.all([
    listarIdsPorCategoria(categoriaOfertas?.id),
    listarIdsPorCategoria(categoriaEquipos?.id),
  ]);
  const productos = [];
  let pagina = 0;
  let totalPaginas;
  do {
    const resultado = await listarPagina(pagina, tamanoPagina);
    productos.push(...resultado.data.map(producto => {
      const id = String(producto.id ?? producto.rowid ?? '');
      return transformarProducto(producto, offerProductIds.has(id), idsEquipos.has(id));
    }));
    totalPaginas = resultado.pagination.page_count;
    pagina += 1;
  } while (pagina < totalPaginas);
  const sinCategoria = productos.filter(producto => !producto.category);
  const concurrencia = 5;
  for (let inicio = 0; inicio < sinCategoria.length; inicio += concurrencia) {
    await Promise.all(sinCategoria.slice(inicio, inicio + concurrencia).map(async producto => {
      const asignadas = await leerCategoriasProducto(producto.id);
      completarCategoria(producto, asignadas, categorias);
    }));
  }
  return productos;
}

async function leerProductoTienda(id, includeStock) {
  const producto = await solicitudHttp('products/' + id, { includestockdata: Number(includeStock) }, { allowNotFound: true });
  if (!producto || !estaHabilitado(producto.status ?? producto.tosell) || String(producto.type ?? producto.fk_product_type) !== '0') {
    return null;
  }
  return producto;
}

export async function obtenerProducto(id) {
  const product = await leerProductoTienda(id, true);
  if (!product) return null;
  const asignadas = await leerCategoriasProducto(id);
  const enCategoriaOfertas = asignadas.some(categoria => normalizarEtiquetaCategoria(categoria.label) === 'ofertas');
  const producto = transformarProducto(product, enCategoriaOfertas, asignadas.some(esCategoriaEquipos));
  if (!producto.category && asignadas.length) {
    completarCategoria(producto, asignadas, await listarCategorias());
  }
  return producto;
}

export async function obtenerImagenProducto(id) {
  const producto = await leerProductoTienda(id, false);
  if (!producto) return null;
  const foto = fotoLocalProducto(producto.ref, producto.label);
  if (foto) return { rutaLocal: foto.ruta };

  const documentos = await solicitudHttp('documents', {
    modulepart: 'product', id, sortfield: 'name', sortorder: 'asc', limit: 100,
  }, { allowNotFound: true });
  if (documentos === null) return null;
  if (!Array.isArray(documentos)) throw new ErrorDolibarr('Dolibarr devolvió una lista de documentos inválida.');

  const archivo = documentos.find(({ name: nombre }) => typeof nombre === 'string' &&
    !/[\\/:\u0000-\u001f]|\.\./.test(nombre) && /\.(?:jpe?g|png|webp|gif)$/i.test(nombre));
  if (!archivo) return null;

  // Documents are stored under the sanitized product reference in this installation.
  const rutaArchivo = typeof archivo.relativename === 'string' && archivo.relativename.endsWith('/' + archivo.name)
    ? archivo.relativename.replace(/^produit\//, '')
    : producto.ref + '/' + archivo.name;
  if (rutaArchivo.split('/').some((part) => !part || part === '.' || part.includes('..') || /[\\:\u0000-\u001f]/.test(part))) {
    throw new ErrorDolibarr('Dolibarr devolvió una ruta de imagen inválida.');
  }
  const imagen = await solicitudHttp('documents/download', {
    modulepart: 'product', original_file: rutaArchivo,
  }, { allowNotFound: true });
  if (!imagen) return null;
  if (!tiposImagen.has(imagen['content-type']) || imagen.encoding !== 'base64' || typeof imagen.content !== 'string') {
    throw new ErrorDolibarr('Dolibarr devolvió una imagen con formato inválido.');
  }
  return { type: imagen['content-type'], bytes: Buffer.from(imagen.content, 'base64') };
}

