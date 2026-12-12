import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ChevronRight, LayoutGrid, List } from 'lucide-react';
import { consultarProductos } from '../servicios/servicioProductos';
import { urlCategoria, filtrarProductos, leerFiltros } from '../utilidades/catalogo';
import BarraLateralCatalogo from '../componentes/productos/BarraLateralCatalogo';
import TarjetaProducto from '../componentes/productos/TarjetaProducto';
import { EstadoBaseVacia, EstadoError, EstadoCargando } from '../componentes/comunes/EstadosDeCarga';
import './PaginaCatalogo.css';

export default function PaginaCatalogo() {
  const [productos,actualizarProductos]=useState([]);
  const [cargando,indicarCarga]=useState(true);
  const [error,marcarError]=useState('');
  const [vista,cambiarVista]=useState('grid');
  const [filtrosAbiertos,mostrarFiltros]=useState(()=>window.matchMedia('(min-width: 901px)').matches);
  useEffect(()=>{const media=window.matchMedia('(min-width: 901px)');const actualizar=()=>mostrarFiltros(media.matches);media.addEventListener('change',actualizar);return()=>media.removeEventListener('change',actualizar);},[]);
  const [parametros,actualizarParametros]=useSearchParams();
  const consulta=parametros.toString();
  const filtros=useMemo(()=>leerFiltros(new URLSearchParams(consulta)),[consulta]);
  const visible=useMemo(()=>filtrarProductos(productos,filtros),[productos,filtros]);
  const cargar=useCallback(async()=>{indicarCarga(true);marcarError('');try{actualizarProductos(await consultarProductos());}catch(e){marcarError(e.message);actualizarProductos([]);}finally{indicarCarga(false);}},[]);
  useEffect(()=>{cargar();},[cargar]);
  function aplicar(borrador) {
    const siguiente=new URLSearchParams();
    for(const clave of ['q','category','subcategory','min','max','sort']) if(borrador[clave]) siguiente.set(clave,borrador[clave]);
    borrador.brands.forEach(b=>siguiente.append('brand',b)); borrador.specs.forEach(s=>siguiente.append('spec',s));
    if(borrador.stock)siguiente.set('stock','1');
    if(borrador.oferta)siguiente.set('oferta','1');
    actualizarParametros(siguiente);
  }
  const { category: categoria, subcategory: subcategoria, q } = filtros;
  const nivelActual = q ? 'Resultados de búsqueda' : subcategoria || categoria || (filtros.oferta ? 'Ofertas' : 'Catálogo');

  return <div className="catalogo-pagina"><div className="contenedor">
    <nav className="ruta" aria-label="Ruta de navegación">
      <Link to="/">Inicio</Link>
      {(categoria || subcategoria || q || filtros.oferta) && (
        <><ChevronRight size={14} aria-hidden="true" /><Link to="/catalogo">Catálogo</Link></>
      )}
      {categoria && (subcategoria || q) && (
        <><ChevronRight size={14} aria-hidden="true" /><Link to={urlCategoria(categoria)}>{categoria}</Link></>
      )}
      {subcategoria && q && (
        <><ChevronRight size={14} aria-hidden="true" /><Link to={urlCategoria(categoria, subcategoria)}>{subcategoria}</Link></>
      )}
      <ChevronRight size={14} aria-hidden="true" />
      <span aria-current="page">{nivelActual}</span>
    </nav>
    <div className="catalogo-encabezado"><div><h1>{filtros.q ? `Resultados para “${filtros.q}”` : nivelActual}</h1><p>Computadoras, componentes y accesorios para tu equipo.</p></div>{!cargando&&!error&&<span role="status" className="catalogo-resultados">{visible.length} de {productos.length} productos</span>}</div>
    <div className="catalogo-distribucion">
      <details className="catalogo-filtros" open={filtrosAbiertos} onToggle={e=>mostrarFiltros(e.currentTarget.open)}><summary>Filtrar productos</summary><BarraLateralCatalogo key={consulta} products={productos} filters={filtros} onApply={aplicar} onReset={()=>actualizarParametros({})}/></details>
      <div className="catalogo-principal">
        <div className="catalogo-barra-herramientas"><div className="catalogo-barra-herramientas__orden"><label htmlFor="catalog-sort">Ordenar por:</label><select id="catalog-sort" value={filtros.sort} onChange={e=>{const siguiente=new URLSearchParams(parametros);siguiente.set('sort',e.target.value);actualizarParametros(siguiente);}}><option value="relevancia">Relevancia</option><option value="precio-asc">Precio: menor a mayor</option><option value="precio-desc">Precio: mayor a menor</option><option value="nombre">Nombre</option></select></div>
          <div className="catalogo-barra-herramientas__vistas" role="group" aria-label="Modo de vista">{[['grid','Vista en cuadrícula',LayoutGrid],['compact','Vista compacta',List]].map(([clave,etiqueta,Icono])=><button key={clave} type="button" className={`vista-alternar-boton ${vista===clave?'esta-activo':''}`} aria-label={etiqueta} aria-pressed={vista===clave} onClick={()=>cambiarVista(clave)}><Icono size={17}/></button>)}</div>
        </div>
        {cargando?<EstadoCargando/>:error?<EstadoError message={error} onRetry={cargar}/>:productos.length===0?<EstadoBaseVacia onRetry={cargar}/>:visible.length===0?<div className="estado-tarjeta"><div><h2>No encontramos productos</h2><p>Prueba con otra búsqueda o elimina alguno de los filtros.</p><button type="button" className="boton boton-contorno" onClick={()=>actualizarParametros({})}>Ver todo el catálogo</button></div></div>:<div className={`catalogo-productos-cuadricula ${vista==='compact'?'catalogo-productos-cuadricula--dos':''}`}>{visible.map(p=><TarjetaProducto key={p._id} product={p}/>)}</div>}
      </div>
    </div>
  </div></div>;
}
