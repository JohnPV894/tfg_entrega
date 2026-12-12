import { useCallback, useEffect, useState } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import { consultarProductos } from '../servicios/servicioProductos';
import { urlCategoria } from '../utilidades/catalogo';
import VitrinaCategorias from '../componentes/inicio/VitrinaCategorias';
import CarruselOfertas from '../componentes/inicio/CarruselOfertas';
import TarjetaProducto from '../componentes/productos/TarjetaProducto';
import {
  EstadoBaseVacia,
  EstadoError,
  EstadoCargando,
} from '../componentes/comunes/EstadosDeCarga';
import './PaginaInicio.css';

const categoriaTorres = 'Ordenadores y Portátiles';
const subcategoriaTorres = 'Torres Gaming';
const referenciasTorresNavidad = ['GAM-BAJO-01', 'GAM-MEDIO-01', 'GAM-MEDIO-02', 'GAM-ALTO-02'];

export default function PaginaInicio() {
  const ubicacion = useLocation();
  const [productos, actualizarProductos] = useState([]);
  const [cargando, indicarCarga] = useState(true);
  const [error, marcarError] = useState('');

  const cargarProductos = useCallback(async () => {
    indicarCarga(true);
    marcarError('');
    try {
      const articulos = await consultarProductos();
      actualizarProductos(articulos);
    } catch (err) {
      marcarError(err.message);
      actualizarProductos([]);
    } finally {
      indicarCarga(false);
    }
  }, []);

  useEffect(() => {
    cargarProductos();
  }, [cargarProductos]);

  useEffect(() => {
    if (ubicacion.hash === '#ofertas') {
      const destino = document.getElementById('ofertas');
      destino?.scrollIntoView({ behavior: 'smooth' });
    }
  }, [ubicacion.hash]);

  const productosEnOferta = productos.filter(articulo => articulo.isOffer && articulo.stock > 0);
  const productosDestacados = productos.filter((articulo) => articulo.isFeatured);
  const torresGaming = referenciasTorresNavidad
    .map(referencia => productos.find(producto => producto.sku === referencia))
    .filter(Boolean);

  const idsOfertas = new Set(productosEnOferta.map(p => p._id));
  const destacadosVisibles = (productosDestacados.length > 0 ? productosDestacados : productos).filter(p => !idsOfertas.has(p._id)).slice(0, 8);

  return (
    <div className="inicio-pagina">
      <section className="inicio-introduccion" aria-labelledby="inicio-titulo">
        <div className="contenedor inicio-introduccion__contenido">
          <h1 id="inicio-titulo">Computadoras y componentes</h1>
          <p>Equipos, componentes y periféricos para trabajar, jugar o renovar tu escritorio.</p>
          <Link to="/catalogo" className="boton inicio-introduccion__enlace">
            Explorar catálogo <ArrowRight size={17} aria-hidden="true" />
          </Link>
        </div>
        <img
          className="inicio-introduccion__foto"
          src="/images/hero/escritorio-fox.jpg"
          alt="Ordenador de sobremesa iluminado, dos monitores y un teclado en un escritorio"
          width="1920"
          height="1280"
          fetchPriority="high"
        />
      </section>
      <section id="ofertas" className="seccion-bloque" aria-labelledby="ofertas-titulo">
        <div className="contenedor">
          <div className="seccion-encabezado">
            <div className="seccion-titulo-grupo ofertas-titulos">
              <h2 className="seccion-titulo" id="ofertas-titulo">Ofertas especiales</h2>
              <p className="ofertas-subtitulo">Regalo de última hora</p>
            </div>
            <Link to="/catalogo?oferta=1&stock=1" className="seccion-enlace">
              <span>Ver todas las ofertas</span>
              <ArrowRight size={16} aria-hidden="true" />
            </Link>
          </div>

          {cargando ? (
            <EstadoCargando />
          ) : error ? (
            <EstadoError message={error} onRetry={cargarProductos} />
          ) : productosEnOferta.length === 0 ? (
            <p className="ofertas-vacias">No hay ofertas disponibles en este momento.</p>
          ) : (
            <CarruselOfertas productos={productosEnOferta} />
          )}
        </div>
      </section>
      <VitrinaCategorias />

      {torresGaming.length > 0 && (
        <section className="seccion-bloque" aria-labelledby="torres-navidad-titulo">
          <div className="contenedor">
            <div className="seccion-encabezado">
              <div className="seccion-titulo-grupo">
                <h2 className="seccion-titulo" id="torres-navidad-titulo">Para Gamers estas navidades</h2>
              </div>
              <Link to={urlCategoria(categoriaTorres, subcategoriaTorres)} className="seccion-enlace">
                <span>Ver todas las torres gaming</span>
                <ArrowRight size={16} aria-hidden="true" />
              </Link>
            </div>
            <div className="torres-navidad-fila">
              {torresGaming.map(producto => (
                <TarjetaProducto key={producto._id} product={producto} />
              ))}
            </div>
          </div>
        </section>
      )}

      {/* Banner intermedio corporativo/montaje */}
      <section className="seccion-bloque">
        <div className="contenedor">
          <div className="promocion-medio-anuncio">
            <div className="promocion-medio-anuncio__texto">
              <span className="promocion-medio-anuncio__antetitulo">Componentes</span>
              <h3>¿Vas a ampliar tu equipo?</h3>
              <p>
                Más memoria, un SSD o una nueva gráfica. Consulta las opciones del catálogo.
              </p>
            </div>
            <Link to={urlCategoria('Componentes para PC')} className="boton boton-contorno">
              <span>Explorar componentes</span>
              <ArrowRight size={17} />
            </Link>
          </div>
        </div>
      </section>

      {destacadosVisibles.length > 0 && <section className="seccion-bloque">
        <div className="contenedor">
          <div className="seccion-encabezado">
            <div className="seccion-titulo-grupo">
              <h2 className="seccion-titulo">Productos destacados</h2>
            </div>
            <Link to="/catalogo" className="seccion-enlace">
              <span>Ir al catálogo completo</span>
              <ArrowRight size={16} />
            </Link>
          </div>

          {cargando ? (
            <EstadoCargando />
          ) : error ? (
            <EstadoError message={error} onRetry={cargarProductos} />
          ) : productos.length === 0 ? (
            <EstadoBaseVacia onRetry={cargarProductos} />
          ) : (
            <div className="productos-cuadricula">
              {destacadosVisibles.map((producto) => (
                <TarjetaProducto
                  key={producto._id}
                  product={producto}
                />
              ))}
            </div>
          )}
        </div>
      </section>}
    </div>
  );
}
