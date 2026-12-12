import { Link } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';
import TarjetaProducto from '../componentes/productos/TarjetaProducto';
import { EstadoError, EstadoCargando } from '../componentes/comunes/EstadosDeCarga';
import { usarCatalogoGuardado, usarProductosGuardados } from '../servicios/ProductosGuardados';
import './PaginaCatalogo.css';

export default function PaginaFavoritos() {
  const { favorites: favoritos, toggleFavorite: alternarFavorito, cargandoGuardados, errorGuardados, sincronizarGuardados } = usarProductosGuardados();
  const { products: productos, error, retry } = usarCatalogoGuardado(favoritos.length > 0);

  return (
    <div className="catalogo-pagina">
      <div className="contenedor">
        <nav className="ruta" aria-label="Ruta de navegación">
          <Link to="/">Inicio</Link>
          <ChevronRight size={14} aria-hidden="true" />
          <span aria-current="page">Favoritos</span>
        </nav>
        <div className="catalogo-encabezado"><h1>Favoritos</h1></div>
        {cargandoGuardados ? (
          <EstadoCargando message="Cargando favoritos…" />
        ) : errorGuardados ? (
          <EstadoError message={errorGuardados} onRetry={() => sincronizarGuardados()} />
        ) : !favoritos.length ? (
          <div className="estado-tarjeta">
            <div>
              <p>Aún no has guardado ningún producto.</p>
              <Link to="/catalogo" className="boton boton-principal">Explorar catálogo</Link>
            </div>
          </div>
        ) : error ? (
          <EstadoError message={error} onRetry={retry} />
        ) : !productos ? (
          <EstadoCargando message="Cargando favoritos…" />
        ) : (
          <div className="catalogo-productos-cuadricula">
            {favoritos.map(id => {
              const producto = productos.get(id);
              if (producto) return <TarjetaProducto key={id} product={producto} />;
              return (
                <article key={id} className="estado-tarjeta">
                  <div>
                    <p>Este producto ya no está en el catálogo.</p>
                    <button type="button" className="boton boton-contorno"
                      onClick={() => alternarFavorito({ id, name: 'Producto no disponible' })}>
                      Quitar de favoritos
                    </button>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
