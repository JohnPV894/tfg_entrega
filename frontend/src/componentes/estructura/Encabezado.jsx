import { useEffect, useState } from 'react';
import { Link, NavLink, useLocation, useNavigate } from 'react-router-dom';
import {
  ChevronDown,
  Heart,
  LayoutGrid,
  Menu,
  Search,
  ShoppingCart,
  User,
  X,
} from 'lucide-react';
import { urlCategoria } from '../../utilidades/catalogo';
import { usarProductosGuardados } from '../../servicios/ProductosGuardados';
import MenuAmpliado from './MenuAmpliado';
import MarcaBitUno from './MarcaBitUno';
import './Encabezado.css';

const CATEGORIAS_RAPIDAS = [{ label: 'Todos los productos', to: '/catalogo' },
  { label: 'Configurador de PC', to: '/configurador' },
  { label: 'Ordenadores', to: urlCategoria('Ordenadores y Portátiles') },
  { label: 'Componentes', to: urlCategoria('Componentes para PC') },
  { label: 'Almacenamiento', to: urlCategoria('Almacenamiento SSD y HDD') },
  { label: 'Monitores', to: urlCategoria('Monitores y Pantallas') },
  { label: 'Periféricos', to: urlCategoria('Periféricos y Oficina') },
  { label: 'Redes', to: urlCategoria('Redes y Conectividad') },
];

export default function Encabezado({ user: usuario }) {
  const { favorites: favoritos, cartCount } = usarProductosGuardados();
  const [menuAmpliadoAbierto, mostrarMenuAmpliado] = useState(false);
  const [navegacionMovilAbierta, mostrarNavegacionMovil] = useState(false);
  const [terminoBusqueda, actualizarTerminoBusqueda] = useState('');

  const navegar = useNavigate();
  const ubicacion = useLocation();
  useEffect(() => {
    actualizarTerminoBusqueda(new URLSearchParams(ubicacion.search).get('q') || '');
    mostrarMenuAmpliado(false); mostrarNavegacionMovil(false);
  }, [ubicacion.pathname, ubicacion.search]);
  useEffect(() => {
    const cerrar = e => { if(e.key === 'Escape') {mostrarMenuAmpliado(false);mostrarNavegacionMovil(false);} };
    window.addEventListener('keydown', cerrar);
    return () => window.removeEventListener('keydown', cerrar);
  }, []);
  function gestionarBusquedaVisual(event) {
    event.preventDefault();
    navegar(terminoBusqueda.trim() ? '/catalogo?' + new URLSearchParams({q:terminoBusqueda.trim()}) : '/catalogo');
  }

  return (
    <header className="sitio-encabezado">
      {/* Cabecera principal */}
      <div className="principal-encabezado">
        <div className="contenedor principal-encabezado__interior">
          <div className="principal-encabezado__marca-grupo">
            <button
              type="button"
              className="movil-menu-alternar"
              aria-label={navegacionMovilAbierta ? "Cerrar menú" : "Abrir menú"}
              aria-expanded={navegacionMovilAbierta}
              onClick={() => mostrarNavegacionMovil((prev) => !prev)}
            >
              {navegacionMovilAbierta ? <X size={22} /> : <Menu size={22} />}
            </button>

            <Link to="/" className="marca-logo" onClick={() => mostrarMenuAmpliado(false)}>
              <MarcaBitUno className="marca-logo__imagen" />
            </Link>

            <div className="catalogo-activador-marco">
              <button
                type="button"
                className={`catalogo-activador-boton ${menuAmpliadoAbierto ? 'esta-activo' : ''}`}
                onClick={() => mostrarMenuAmpliado((prev) => !prev)}
                aria-expanded={menuAmpliadoAbierto}
              >
                <LayoutGrid size={18} />
                <span>Catálogo</span>
                <ChevronDown size={16} className="catalog-trigger-btn__chevron" />
              </button>
            </div>
          </div>

          {/* Buscador prominente (exclusivamente visual) */}
          <form className="encabezado-busqueda" onSubmit={gestionarBusquedaVisual} role="search">
            <input
              type="search"
              className="encabezado-busqueda__entrada"
              placeholder="Buscar por producto, marca o referencia"
              value={terminoBusqueda}
              onChange={(e) => actualizarTerminoBusqueda(e.target.value)}
              aria-label="Buscar productos"
            />
            <button type="submit" className="encabezado-busqueda__boton" aria-label="Buscar">
              <Search size={18} />
              <span>Buscar</span>
            </button>
          </form>

          {/* Acciones de usuario a la derecha */}
          <div className="encabezado-acciones">
            <NavLink to="/favoritos" className="encabezado-accion-articulo" aria-label={`Favoritos: ${favoritos.length} productos`}>
              <span className="encabezado-accion-articulo__icono">
                <Heart size={20} />
                {favoritos.length > 0 && <span className="accion-insignia accion-insignia--cian" aria-hidden="true">{favoritos.length}</span>}
              </span>
              <span className="encabezado-accion-articulo__etiqueta">Favoritos</span>
            </NavLink>

            <NavLink to={usuario ? '/perfil' : '/acceso'} className="encabezado-accion-articulo">
              <span className="encabezado-accion-articulo__icono">
                <User size={20} />
              </span>
              <span className="encabezado-accion-articulo__etiqueta">{usuario ? 'Mi cuenta' : 'Acceder'}</span>
            </NavLink>

            <NavLink to="/carrito" className="encabezado-accion-articulo encabezado-accion-articulo--carrito" aria-label={`Carrito: ${cartCount} unidades`}>
              <span className="encabezado-accion-articulo__icono">
                <ShoppingCart size={20} />
                {cartCount > 0 && <span className="accion-insignia accion-insignia--ambar" aria-hidden="true">{cartCount}</span>}
              </span>
              <span className="encabezado-accion-articulo__etiqueta">Carrito</span>
            </NavLink>
          </div>
        </div>

        {/* Mega-menú desplegable */}
        {menuAmpliadoAbierto && (
          <MenuAmpliado onClose={() => mostrarMenuAmpliado(false)} />
        )}
      </div>

      {/* Barra secundaria de categorías */}
      <nav
        className={`categoria-navegacion-franja ${navegacionMovilAbierta ? 'esta-abierto' : ''}`}
        aria-label="Categorías principales"
      >
        <div className="contenedor categoria-navegacion-franja__interior">
          <div className="categoria-navegacion-franja__enlaces">
            {CATEGORIAS_RAPIDAS.map((articulo) => (
              <Link
                key={articulo.label}
                to={articulo.to}
                className="categoria-navegacion-indicador"
                onClick={() => mostrarNavegacionMovil(false)}
              >
                {articulo.label}
              </Link>
            ))}
            <Link to="/ayuda" className="categoria-navegacion-indicador" onClick={() => mostrarNavegacionMovil(false)}>Ayuda</Link>
            <Link to="/contacto" className="categoria-navegacion-indicador" onClick={() => mostrarNavegacionMovil(false)}>Contacto</Link>
          </div>

        </div>
      </nav>
    </header>
  );
}

