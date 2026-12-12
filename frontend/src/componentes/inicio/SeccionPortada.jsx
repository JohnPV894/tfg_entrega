import { Link } from 'react-router-dom';
import { ArrowRight, Cpu, Flame, HelpCircle, Sparkles } from 'lucide-react';
import { formatearPrecio, obtenerPorcentajeDescuento } from '../../utilidades/formatos';
import './SeccionPortada.css';

export default function SeccionPortada({ spotlightProduct }) {
  const discount = spotlightProduct
    ? obtenerPorcentajeDescuento(spotlightProduct.price, spotlightProduct.oldPrice)
    : 0;

  return (
    <section className="portada-seccion">
      <div className="contenedor portada-cuadricula">
        {/* Banner principal promocional */}
        <div className="portada-principal-anuncio">
          <img
            src="/images/hero/hero-banner.jpg"
            alt="Estación PC Gaming y Workstation BitUno"
            className="portada-principal-anuncio__fondo"
          />
          <div className="portada-principal-anuncio__capa" />

          <div className="portada-principal-anuncio__contenido">
            <span className="portada-antetitulo">
              <Sparkles size={14} />
              Componentes para cada idea
            </span>
            <h1>Arma tu próximo gran proyecto.</h1>
            <p>
              Explora computadoras, componentes y periféricos en un catálogo conectado a Dolibarr.
              Encuentra las piezas que encajan con lo que quieres crear.
            </p>

            <div className="portada-accion-grupo">
              <Link to="/catalogo" className="boton boton-acento">
                <span>Explorar catálogo</span>
                <ArrowRight size={17} />
              </Link>
              <a href="#ofertas" className="boton portada-secundarias-boton">
                <Flame size={17} />
                <span>Ver productos</span>
              </a>
            </div>

            <div className="portada-metricas">
              <div className="portada-metrica">
                <Cpu size={16} />
                <span>Catálogo conectado</span>
              </div>
              <div className="portada-metrica">
                <HelpCircle size={16} />
                <span>Ayuda para elegir</span>
              </div>
            </div>
          </div>
        </div>

        {/* Enlaces de ayuda y producto destacado */}
        <div className="portada-lateral-columna">
          <div className="portada-lateral-tarjeta portada-lateral-tarjeta--configuracion">
            <div className="portada-lateral-tarjeta__superior">
              <span className="portada-lateral-indicador">Estamos para ayudarte</span>
              <HelpCircle size={20} className="portada-lateral-tarjeta__icono" />
            </div>
            <h3>¿No sabes por dónde empezar?</h3>
            <p>
              Consulta respuestas sobre el catálogo, las cuentas y la compatibilidad de componentes.
            </p>
            <Link to="/ayuda" className="portada-lateral-enlace-boton">
              <span>Visitar centro de ayuda</span>
              <ArrowRight size={15} />
            </Link>
          </div>

          <div className="portada-lateral-tarjeta portada-lateral-tarjeta--destacado">
            <div className="portada-lateral-tarjeta__superior">
              <span className="portada-lateral-indicador portada-lateral-indicador--ambar">
              Selección del catálogo
              </span>
              {discount > 0 && (
                <span className="portada-descuento-etiqueta">-{discount}%</span>
              )}
            </div>

            {spotlightProduct ? (
              <Link
                to={`/producto/${spotlightProduct._id}`}
                className="destacado-producto-cuadro"
              >
                <div className="destacado-producto-cuadro__imagen">
                  <img
                    src={spotlightProduct.image}
                    alt={spotlightProduct.name}
                  />
                </div>
                <div className="destacado-producto-cuadro__informacion">
                  <span className="destacado-producto-cuadro__marca">
                    {spotlightProduct.brand}
                  </span>
                  <h4>{spotlightProduct.name}</h4>
                  <div className="destacado-producto-cuadro__precios">
                    <strong>{formatearPrecio(spotlightProduct.price)}</strong>
                    {spotlightProduct.oldPrice && (
                      <span>{formatearPrecio(spotlightProduct.oldPrice)}</span>
                    )}
                  </div>
                </div>
              </Link>
            ) : (
              <div className="destacado-marcador">
                <h4>Productos conectados a Dolibarr</h4>
                <p>
                  Cuando la colección de productos responde desde Dolibarr, aquí se muestra
                  un elemento destacado del catálogo.
                </p>
              </div>
            )}
          </div>
        </div>
      </div>
    </section>
  );
}

