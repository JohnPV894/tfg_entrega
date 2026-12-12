import { Link } from 'react-router-dom';
import MarcaBitUno from './MarcaBitUno';
import './PieDePagina.css';
import { urlCategoria } from '../../utilidades/catalogo';

export default function PieDePagina() {
  return (
    <footer className="sitio-pie">
      <div className="pie-principal">
        <div className="contenedor pie-principal__cuadricula">
          <div className="pie-columna footer-col--brand">
            <Link to="/" className="pie-logo">
              <MarcaBitUno className="pie-logo__imagen" />
            </Link>
            <p className="pie-marca-descripcion">Computadoras, componentes y accesorios para montar tu equipo a tu manera.</p>
          </div>
          <div className="pie-columna">
            <h4>Explora</h4>
            <ul>
              <li><Link to="/catalogo">Catálogo de productos</Link></li><li><Link to={urlCategoria("Componentes para PC")}>Componentes</Link></li><li><Link to={urlCategoria("Redes y Conectividad")}>Redes y conectividad</Link></li>
              <li><Link to="/carrito">Tu carrito</Link></li>
              <li><Link to="/favoritos">Favoritos</Link></li>
              <li><Link to="/perfil">Mi cuenta</Link></li>
            </ul>
          </div>
          <div className="pie-columna">
            <h4>Información</h4>
            <ul>
              <li><Link to="/ayuda#preguntas-pedidos">Envíos y devoluciones</Link></li>
              <li><Link to="/ayuda">Preguntas frecuentes</Link></li>
              <li><Link to="/contacto">Contacto</Link></li>
              <li><Link to="/aviso-legal">Aviso legal</Link></li>
              <li><Link to="/politica-de-privacidad">Política de privacidad</Link></li>
              <li><Link to="/politica-de-cookies">Política de cookies</Link></li>
            </ul>
          </div>
          <div className="pie-columna pie-columna--ubicacion">
            <h4>BitUno en Vigo</h4>
            <p>Vigo, Pontevedra<br />Galicia · España</p>
          </div>
        </div>
      </div>
      <div className="pie-inferior">
        <div className="contenedor pie-inferior__interior">
          <span>© 2026 BitUno</span>
        </div>
      </div>
    </footer>
  );
}
