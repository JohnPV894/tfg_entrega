import { Link } from 'react-router-dom';
import { Heart, ShoppingCart } from 'lucide-react';
import EstrellasCalificacion from '../comunes/EstrellasCalificacion';
import { unidadesDisponibles, usarProductosGuardados } from '../../servicios/ProductosGuardados';
import {
  formatearPrecio,
  obtenerPorcentajeDescuento,
  obtenerIndicadorExistencias,
} from '../../utilidades/formatos';
import './TarjetaProducto.css';

export default function TarjetaProducto({ product: producto }) {
  const { favorites: favoritos, cart: carrito, toggleFavorite: alternarFavorito, addToCart: agregarAlCarrito } = usarProductosGuardados();
  const esFavorito = favoritos.includes(producto.id);
  const existencias = unidadesDisponibles(producto);
  const enLimiteDelCarrito = (carrito[producto.id] ?? 0) >= existencias;
  const discount = obtenerPorcentajeDescuento(producto.price, producto.oldPrice);
  const datosExistencias = obtenerIndicadorExistencias(producto.stock);
  const ahorro =
    producto.oldPrice && producto.oldPrice > producto.price
      ? producto.oldPrice - producto.price
      : 0;

  return (
    <article className="producto-tarjeta">
      <div className="producto-tarjeta__multimedia">
        <Link to={`/producto/${producto._id}`} className="producto-tarjeta__imagen-cuadro">
          <img
            src={producto.image}
            alt={producto.imagenOrientativa ? `Imagen orientativa de ${producto.name}` : producto.name}
            loading="lazy"
            onError={(event) => {
              const imagen = event.currentTarget;
              if (!imagen.src.endsWith('/images/products/unavailable.svg')) {
                imagen.src = '/images/products/unavailable.svg';
              }
            }}
          />
        </Link>
        <div className="producto-tarjeta__superior-barra">
          <div className="producto-tarjeta__insignias">
            {discount > 0 && (
              <span className="insignia insignia--descuento">-{discount}%</span>
            )}
            {producto.badge && (
              <span className="insignia insignia--etiqueta">{producto.badge}</span>
            )}
          </div>

          <div className="producto-tarjeta__rapidos-iconos">
            <button
              type="button"
              className="tarjeta-icono-boton"
              aria-label={`Favorito: ${producto.name}`}
              aria-pressed={esFavorito}
              onClick={() => alternarFavorito(producto)}
            >
              <Heart size={15} fill={esFavorito ? 'currentColor' : 'none'} />
            </button>
          </div>
        </div>
      </div>

      {/* Metadatos y título */}
      <div className="producto-tarjeta__cuerpo">
        <div className="producto-tarjeta__metadatos">
          <span className="producto-tarjeta__marca">{producto.brand}</span>
          {producto.sku && <span className="producto-tarjeta__sku">{producto.sku}</span>}
        </div>

        <Link to={`/producto/${producto._id}`} className="producto-tarjeta__titulo">
          {producto.name}
        </Link>

        {producto.fichaEquipo?.resumen && (
          <p className="producto-tarjeta__resumen">{producto.fichaEquipo.resumen}</p>
        )}

        {Array.isArray(producto.highlights) && producto.highlights.length > 0 && (
          <ul className="producto-tarjeta__destacados">
            {producto.highlights.slice(0, 3).map((articulo) => (
              <li key={articulo}>{articulo}</li>
            ))}
          </ul>
        )}

        <div className="producto-tarjeta__estado-fila">
          <EstrellasCalificacion
            rating={producto.rating}
            reviewsCount={producto.reviewsCount}
          />
          <span className={`existencias-indicador existencias-indicador--${datosExistencias.variant}`}>
            {datosExistencias.label}
          </span>
        </div>
      </div>

      {/* Pie con precios y acción de carrito */}
      <div className="producto-tarjeta__pie">
        <div className="producto-tarjeta__precios">
          <div className="producto-tarjeta__precio-linea">
            <strong className="producto-tarjeta__precio">
              {formatearPrecio(producto.price)}
            </strong>
            {producto.oldPrice && (
              <span className="producto-tarjeta__anterior-precio">
                {formatearPrecio(producto.oldPrice)}
              </span>
            )}
          </div>
          {ahorro > 0 && (
            <span className="producto-tarjeta__ahorro">
              Ahorras {formatearPrecio(ahorro)}
            </span>
          )}
        </div>

        <button
          type="button"
          className="boton boton-principal producto-tarjeta__accion"
          onClick={() => agregarAlCarrito(producto)}
          disabled={enLimiteDelCarrito}
        >
          <ShoppingCart size={16} />
          <span>{!existencias ? 'Agotado' : enLimiteDelCarrito ? 'Límite de stock en carrito' : 'Añadir al carrito'}</span>
        </button>
      </div>
    </article>
  );
}

