import { useState } from 'react';
import { SlidersHorizontal } from 'lucide-react';
import { textoBuscable, normalizar } from '../../utilidades/catalogo';
import './BarraLateralCatalogo.css';

export default function BarraLateralCatalogo({ products: productos, filters: filtros, onApply, onReset }) {
  const [borrador, actualizarBorrador] = useState(filtros);
  const [error, marcarError] = useState('');
  const categorias = [...new Set(productos.map(p => p.category).filter(Boolean))].sort();
  const marcas = [...new Set(productos.map(p => p.brand).filter(Boolean))].sort();
  const especificaciones = ['DDR4', 'DDR5', 'NVMe', 'Wi-Fi 7', 'Inalámbrico'].filter(s => productos.some(p => textoBuscable(p).includes(normalizar(s))));
  const cambiar = (clave, valor) => actualizarBorrador(prev => ({ ...prev, [clave]: valor }));
  const alternar = (clave, valor) => cambiar(clave, borrador[clave].includes(valor) ? borrador[clave].filter(v => v !== valor) : [...borrador[clave], valor]);
  function enviarFormulario(e) {
    e.preventDefault();
    if (borrador.min !== '' && borrador.max !== '' && Number(borrador.min) > Number(borrador.max)) { marcarError('El precio mínimo no puede superar al máximo.'); return; }
    marcarError(''); onApply(borrador);
  }
  return <aside className="catalogo-barra-lateral" aria-label="Filtros del catálogo">
    <div className="catalogo-barra-lateral__encabezado"><div className="catalogo-barra-lateral__titulo"><SlidersHorizontal size={18}/><h2>Filtros</h2></div></div>
    <form onSubmit={enviarFormulario}>
      <div className="barra-lateral-grupo"><h3>Categoría</h3><select aria-label="Categoría" value={borrador.category} onChange={e => actualizarBorrador(prev => ({...prev, category:e.target.value, subcategory:''}))}><option value="">Todas las categorías</option>{categorias.map(c=><option key={c}>{c}</option>)}</select></div>
      {borrador.subcategory && <div className="barra-lateral-grupo"><span>{borrador.subcategory}</span><button type="button" className="seccion-enlace filtro-limpiar" onClick={()=>cambiar('subcategory','')}>Quitar subcategoría</button></div>}
      <div className="barra-lateral-grupo"><h3>Precio (€)</h3><div className="precio-entradas-fila">
        <label><span>Mín.</span><input aria-label="Precio mínimo" type="number" min="0" step="0.01" value={borrador.min} onChange={e=>cambiar('min',e.target.value)}/></label>
        <label><span>Máx.</span><input aria-label="Precio máximo" type="number" min="0" step="0.01" value={borrador.max} onChange={e=>cambiar('max',e.target.value)}/></label>
      </div></div>
      <div className="barra-lateral-grupo"><h3>Marca</h3><div className="barra-lateral-checks">{marcas.map(b=><label key={b} className="barra-lateral-verificacion-articulo"><input type="checkbox" checked={borrador.brands.includes(b)} onChange={()=>alternar('brands',b)}/><span>{b}</span></label>)}</div></div>
      <div className="barra-lateral-grupo"><label className="barra-lateral-verificacion-articulo"><input type="checkbox" checked={borrador.stock} onChange={e=>cambiar('stock',e.target.checked)}/><span>Solo productos en stock</span></label></div>
      <div className="barra-lateral-grupo"><label className="barra-lateral-verificacion-articulo"><input type="checkbox" checked={borrador.oferta} onChange={e=>cambiar('oferta',e.target.checked)}/><span>Solo productos en oferta</span></label></div>
      {especificaciones.length>0 && <div className="barra-lateral-grupo"><h3>Características</h3><div className="barra-lateral-checks">{especificaciones.map(s=><label key={s} className="barra-lateral-verificacion-articulo"><input type="checkbox" checked={borrador.specs.includes(s)} onChange={()=>alternar('specs',s)}/><span>{s}</span></label>)}</div></div>}
      {error && <p role="alert" className="filtro-error">{error}</p>}
      <div className="barra-lateral-acciones"><button className="boton boton-principal" type="submit">Aplicar filtros</button><button type="button" className="boton boton-contorno" onClick={onReset}>Restablecer</button></div>
    </form>
  </aside>;
}
