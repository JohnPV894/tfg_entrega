import { useCallback, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import {
  ArrowLeft,
  Check,
  ChevronRight,
  Heart,
  Minus,
  Plus,
  ShieldCheck,
  ShoppingCart,
  Store,
  Truck,
} from 'lucide-react';
import { consultarProductoPorId } from '../servicios/servicioProductos';
import { urlCategoria } from '../utilidades/catalogo';
import { unidadesDisponibles, usarProductosGuardados } from '../servicios/ProductosGuardados';
import EstrellasCalificacion from '../componentes/comunes/EstrellasCalificacion';
import ResenasProducto from '../componentes/productos/ResenasProducto';
import FichaComputadora, { ResumenComputadora } from '../componentes/productos/FichaComputadora';
import { EstadoError, EstadoCargando } from '../componentes/comunes/EstadosDeCarga';
import {
  formatearPrecio,
  obtenerPorcentajeDescuento,
  obtenerIndicadorExistencias,
} from '../utilidades/formatos';
import './PaginaDetalleProducto.css';

export default function PaginaDetalleProducto({ user: usuario }) {
  const { id } = useParams();
  const { favorites: favoritos, cart: carrito, toggleFavorite: alternarFavorito, addToCart: agregarAlCarrito } = usarProductosGuardados();
  const [producto, actualizarProducto] = useState(null);
  const [cargando, indicarCarga] = useState(true);
  const [error, marcarError] = useState('');
  const [pestanaActiva, cambiarPestanaActiva] = useState('specs');
  const [cantidadSeleccionada, elegirCantidad] = useState(1);
  const actualizarCalificacion = useCallback((productId, { rating: calificacion, reviewsCount }) => {
    actualizarProducto(actual => actual?.id === productId ? { ...actual, rating: calificacion, reviewsCount } : actual);
  }, []);

  const cargarProducto = useCallback(async () => {
    indicarCarga(true);
    marcarError('');
    try {
      const articulo = await consultarProductoPorId(id);
      actualizarProducto(articulo);
    } catch (err) {
      marcarError(err.message);
      actualizarProducto(null);
    } finally {
      indicarCarga(false);
    }
  }, [id]);

  useEffect(() => {
    elegirCantidad(1);
    cambiarPestanaActiva('specs');
    cargarProducto();
  }, [cargarProducto]);

  if (cargando) {
    return (
      <div className="detalle-pagina">
        <div className="contenedor">
          <EstadoCargando message="Consultando ficha del producto en Dolibarr..." />
        </div>
      </div>
    );
  }

  if (error || !producto) {
    return (
      <div className="detalle-pagina">
        <div className="contenedor">
          <EstadoError
            message={error || 'No se pudo cargar el producto desde Dolibarr.'}
            onRetry={cargarProducto}
          />
          <div style={{ marginTop: 18 }}>
            <Link to="/catalogo" className="boton boton-contorno">
              <ArrowLeft size={16} />
              Volver al catálogo
            </Link>
          </div>
        </div>
      </div>
    );
  }

  const descripcion = producto.description.replace('Precio sin IVA y stock de ejemplo.', '').trim();
  const fichaEquipo = producto.fichaEquipo;
  const discount = obtenerPorcentajeDescuento(producto.price, producto.oldPrice);
  const datosExistencias = obtenerIndicadorExistencias(producto.stock);
  const esFavorito = favoritos.includes(producto.id);
  const existencias = unidadesDisponibles(producto);
  const restantes = Math.max(0, existencias - (carrito[producto.id] ?? 0));
  const cantidad = Math.min(cantidadSeleccionada, restantes);
  const enlaceProducto = producto.urlPublica ?? new URL(
    window.location.pathname,
    window.location.origin,
  ).href;
  const mensajeWhatsApp = `*${producto.name}*\n${formatearPrecio(producto.price)}\n${enlaceProducto}`;

  return (
    <div className="detalle-pagina">
      <div className="contenedor">
        <nav className="ruta" aria-label="Ruta de navegación">
          <Link to="/">Inicio</Link>
          <ChevronRight size={14} aria-hidden="true" />
          <Link to="/catalogo">Catálogo</Link>
          {producto.category && (
            <>
              <ChevronRight size={14} aria-hidden="true" />
              <Link to={urlCategoria(producto.category)}>{producto.category}</Link>
            </>
          )}
          {producto.subcategory && (
            <>
              <ChevronRight size={14} aria-hidden="true" />
              <Link to={urlCategoria(producto.category, producto.subcategory)}>{producto.subcategory}</Link>
            </>
          )}
          <ChevronRight size={14} aria-hidden="true" />
          <span aria-current="page">{producto.name}</span>
        </nav>

        <header className="detalle-encabezado">
          <div className="detalle-informacion__superior">
            {producto.category && <Link to={urlCategoria(producto.category)} className="detalle-categoria-etiqueta">{producto.category}</Link>}
            <EstrellasCalificacion rating={producto.rating} reviewsCount={producto.reviewsCount} />
          </div>
          <h1>{producto.name}</h1>
        </header>

        <div className="detalle-principal-tarjeta">
          {/* Galería / imagen principal */}
          <div className="detalle-galeria">
            <div className="detalle-galeria__insignias">
              {discount > 0 && (
                <span className="insignia insignia--descuento">-{discount}% DTO</span>
              )}
              {producto.badge && (
                <span className="insignia insignia--etiqueta">{producto.badge}</span>
              )}
            </div>

            <div className="detalle-galeria__escenario" key={producto.id}>
              <img
                className="detalle-galeria__fondo"
                src={producto.image}
                alt=""
                onError={(event) => { event.currentTarget.hidden = true; }}
              />
              <img
                className="detalle-galeria__foto"
                src={producto.image}
                alt={producto.name}
                onError={(event) => {
                  const imagen = event.currentTarget;
                  if (!imagen.src.endsWith('/images/products/unavailable.svg')) {
                    imagen.src = '/images/products/unavailable.svg';
                  }
                }}
              />
            </div>

            <div className="detalle-galeria__metadatos-franja">
              {producto.imagenOrientativa && <span>Imagen orientativa</span>}
              {producto.brand && <span>Marca: <strong>{producto.brand}</strong></span>}
              {producto.sku && <span>Ref.: <code>{producto.sku}</code></span>}
            </div>
          </div>

          {/* Información de compra y especificaciones clave */}
          <div className="detalle-informacion">
            {fichaEquipo
              ? <ResumenComputadora ficha={fichaEquipo} />
              : <p className="detalle-breve-descripcion">{descripcion}</p>}

            {!fichaEquipo && Array.isArray(producto.highlights) && producto.highlights.length > 0 && (
              <ul className="detalle-destacados">
                {producto.highlights.map((articulo) => (
                  <li key={articulo}>
                    <Check size={15} />
                    <span>{articulo}</span>
                  </li>
                ))}
              </ul>
            )}

            <div className="detalle-compra-cuadro">
              <div className="detalle-compra-cuadro__precio-fila">
                <div>
                  <strong className="detalle-precio">{formatearPrecio(producto.price)}</strong>
                  {producto.oldPrice && (
                    <span className="detalle-anterior-precio">
                      {formatearPrecio(producto.oldPrice)}
                    </span>
                  )}
                  <span className="detalle-iva-nota">IVA incluido</span>
                </div>
                <span className={`existencias-indicador existencias-indicador--${datosExistencias.variant}`}>
                  {datosExistencias.label}
                </span>
              </div>

              <div className="detalle-compra-cuadro__acciones">
                <div className="cantidad-visual-control" role="group" aria-label="Cantidad">
                  <button
                    type="button"
                    onClick={() => elegirCantidad(cantidad - 1)}
                    disabled={cantidad <= 1}
                    aria-label="Reducir cantidad"
                  >
                    <Minus size={15} />
                  </button>
                  <span>{cantidad}</span>
                  <button
                    type="button"
                    onClick={() => elegirCantidad(cantidad + 1)}
                    disabled={cantidad >= restantes}
                    aria-label="Aumentar cantidad"
                  >
                    <Plus size={15} />
                  </button>
                </div>

                <button
                  type="button"
                  className="boton boton-principal detalle-compra-boton"
                  disabled={!restantes}
                  onClick={() => {
                    agregarAlCarrito(producto, cantidad);
                    elegirCantidad(1);
                  }}
                >
                  <ShoppingCart size={18} />
                  <span>{!existencias ? 'Agotado' : !restantes ? 'Límite de stock en carrito' : 'Añadir al carrito'}</span>
                </button>

              </div>

              <div className="detalle-secundarias-acciones">
                <button
                  type="button"
                  aria-pressed={esFavorito}
                  aria-label={`${esFavorito ? 'Quitar de favoritos' : 'Guardar en favoritos'}: ${producto.name}`}
                  onClick={() => alternarFavorito(producto)}
                >
                  <Heart size={15} fill={esFavorito ? 'currentColor' : 'none'} />
                  <span>{esFavorito ? 'Quitar de favoritos' : 'Guardar en favoritos'}</span>
                </button>
                <a
                  href={`https://wa.me/?text=${encodeURIComponent(mensajeWhatsApp)}`}
                  target="_blank"
                  rel="noopener noreferrer"
                >
                  <svg width="16" height="16" viewBox="0 0 16 16" fill="currentColor" aria-hidden="true">
                    <path d="M13.601 2.326A7.854 7.854 0 0 0 7.994 0C3.627 0 .068 3.558.064 7.926c0 1.399.366 2.76 1.057 3.965L0 16l4.204-1.102a7.93 7.93 0 0 0 3.79.966h.004c4.368 0 7.926-3.558 7.93-7.93a7.898 7.898 0 0 0-2.327-5.608zM7.994 14.521a6.57 6.57 0 0 1-3.352-.918l-.24-.144-2.494.654.666-2.433-.156-.251a6.55 6.55 0 0 1-1.007-3.503 6.59 6.59 0 0 1 11.244-4.65 6.56 6.56 0 0 1 1.929 4.658c-.004 3.631-2.959 6.587-6.59 6.587z" />
                    <path d="M11.61 9.593c-.198-.1-1.171-.578-1.353-.645-.181-.066-.313-.1-.446.1-.132.198-.511.645-.627.777-.115.132-.23.149-.429.05-.198-.1-.836-.309-1.592-.984-.589-.526-.987-1.175-1.102-1.373-.116-.198-.013-.305.087-.404.089-.089.198-.231.297-.347.099-.115.132-.198.198-.33.066-.132.033-.248-.017-.347-.049-.1-.446-1.074-.611-1.47-.161-.385-.325-.333-.446-.339l-.38-.007c-.132 0-.347.05-.528.248-.182.198-.694.677-.694 1.652s.71 1.916.81 2.048c.099.132 1.397 2.134 3.385 2.993.473.204.842.326 1.13.418.475.151.907.13 1.249.078.381-.057 1.172-.479 1.337-.941.165-.463.165-.86.116-.942-.05-.083-.182-.132-.38-.232z" />
                  </svg>
                  <span>Compartir por WhatsApp</span>
                </a>
              </div>
            </div>

          </div>
        </div>

        {fichaEquipo ? <FichaComputadora ficha={fichaEquipo} descripcion={descripcion} /> : (
        <div className="detalle-pestanas-tarjeta">
          <div className="detalle-pestanas-navegacion" role="tablist">
            <button
              type="button"
              role="tab"
              aria-selected={pestanaActiva === 'specs'}
              className={`detalle-pestana-boton ${pestanaActiva === 'specs' ? 'esta-activo' : ''}`}
              onClick={() => cambiarPestanaActiva('specs')}
            >
              Características técnicas
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={pestanaActiva === 'desc'}
              className={`detalle-pestana-boton ${pestanaActiva === 'desc' ? 'esta-activo' : ''}`}
              onClick={() => cambiarPestanaActiva('desc')}
            >
              Descripción general
            </button>
          </div>

          <div className="detalle-pestanas-panel">
            {pestanaActiva === 'specs' && (
              <div className="specs-table-wrap">
                {Array.isArray(producto.specs) && producto.specs.length > 0 ? (
                  <table className="especificaciones-tabla">
                    <tbody>
                      {producto.specs.map((row) => (
                        <tr key={row.label}>
                          <th scope="row">{row.label}</th>
                          <td>{row.value}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                ) : (
                  <p className="detalle-panel-texto">
                    Este producto no incluye especificaciones técnicas adicionales.
                  </p>
                )}
              </div>
            )}

            {pestanaActiva === 'desc' && (
              <div className="detalle-panel-texto">
                <h3>{producto.name}</h3>
                <p>{descripcion}</p>
              </div>
            )}

          </div>
        </div>
        )}
        <ResenasProducto key={producto.id} id={producto.id} user={usuario} onSummary={actualizarCalificacion} />
      </div>
    </div>
  );
}

