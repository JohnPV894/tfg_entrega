export const normalizar = valor => String(valor ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/\s+/g, ' ').trim();
export const textoBuscable = p => normalizar([p.name, p.sku, p.brand, p.description, p.subcategory, ...(p.highlights || []), ...(p.specs || []).map(s => `${s.label} ${s.value}`)].join(' '));
export const urlCategoria = (categoria = '', subcategoria = '') => '/catalogo?' + new URLSearchParams({ ...(categoria && { category: categoria }), ...(subcategoria && { subcategory: subcategoria }) });

export function leerFiltros(parametros) {
  return { q: parametros.get('q') || '', category: parametros.get('category') || '', subcategory: parametros.get('subcategory') || '', min: parametros.get('min') || '', max: parametros.get('max') || '', brands: parametros.getAll('brand'), specs: parametros.getAll('spec'), stock: parametros.get('stock') === '1', oferta: parametros.get('oferta') === '1', sort: parametros.get('sort') || 'relevancia' };
}

export function filtrarProductos(productos, filtros) {
  const consulta = normalizar(filtros.q).split(' ').filter(Boolean);
  const finito = v => v !== '' && v != null && Number.isFinite(Number(v));
  const resultado = productos.filter(p => {
    const texto = textoBuscable(p);
    return consulta.every(word => texto.includes(word)) &&
      (!filtros.category || normalizar(p.category) === normalizar(filtros.category)) &&
      (!filtros.subcategory || normalizar(p.subcategory) === normalizar(filtros.subcategory)) &&
      (!finito(filtros.min) || p.price >= Number(filtros.min)) &&
      (!finito(filtros.max) || p.price <= Number(filtros.max)) &&
      (!filtros.stock || p.stock > 0) &&
      (!filtros.oferta || p.isOffer) &&
      (!filtros.brands?.length || filtros.brands.some(b => normalizar(b) === normalizar(p.brand))) &&
      (!filtros.specs?.length || filtros.specs.every(s => texto.includes(normalizar(s))));
  });
  if (filtros.sort === 'precio-asc') resultado.sort((a,b) => a.price-b.price);
  if (filtros.sort === 'precio-desc') resultado.sort((a,b) => b.price-a.price);
  if (filtros.sort === 'nombre') resultado.sort((a,b) => a.name.localeCompare(b.name, 'es'));
  return resultado;
}
