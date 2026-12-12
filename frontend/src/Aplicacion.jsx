import { useCallback, useEffect, useRef, useState } from 'react';
import { BrowserRouter, Link, Route, Routes, useLocation } from 'react-router-dom';
import AvisoTemporal from './componentes/comunes/AvisoTemporal';
import Encabezado from './componentes/estructura/Encabezado';
import PieDePagina from './componentes/estructura/PieDePagina';
import PaginaInicio from './paginas/PaginaInicio';
import PaginaCatalogo from './paginas/PaginaCatalogo';
import PaginaDetalleProducto from './paginas/PaginaDetalleProducto';
import PaginaCarrito from './paginas/PaginaCarrito';
import PaginaConfigurador from './paginas/PaginaConfigurador';
import PaginaFavoritos from './paginas/PaginaFavoritos';
import PaginaPerfil from './paginas/PaginaPerfil';
import PaginaAcceso from './paginas/PaginaAcceso';
import PaginaAyuda from './paginas/PaginaAyuda';
import PaginaLegal, { titulosLegales } from './paginas/PaginaLegal';
import PaginaContacto from './paginas/PaginaContacto';
import { solicitarConAutenticacion } from './servicios/servicioAutenticacion';
import { ProveedorProductosGuardados } from './servicios/ProductosGuardados';

function DesplazarAlInicio() {
  const { pathname: rutaActual } = useLocation();
  useEffect(() => { window.scrollTo(0, 0); }, [rutaActual]);
  return null;
}

export default function Aplicacion() {
  const [aviso, actualizarAviso] = useState(null);
  const [usuario, actualizarUsuario] = useState();
  const cerrarSesionVencida = useCallback(() => actualizarUsuario(null), []);

  useEffect(() => {
    const controlador = new AbortController();
    solicitarConAutenticacion('me', undefined, controlador.signal)
      .then(actualizarUsuario)
      .catch(() => {
        if (!controlador.signal.aborted) actualizarUsuario(null);
      });
    return () => controlador.abort();
  }, []);
  const temporizador = useRef();
  const mostrarAviso = useCallback((titulo, mensaje) => {
    clearTimeout(temporizador.current);
    actualizarAviso({ title: titulo, message: mensaje });
    temporizador.current = setTimeout(() => actualizarAviso(null), 6500);
  }, []);
  function confirmarCuentaEliminada() {
    actualizarUsuario(null);
    mostrarAviso('Cuenta eliminada', 'Tu cuenta se eliminó.');
  }
  useEffect(() => () => clearTimeout(temporizador.current), []);

  return (
    <BrowserRouter>
      <ProveedorProductosGuardados onNotice={mostrarAviso} usuario={usuario} alVencerSesion={cerrarSesionVencida}>
      <DesplazarAlInicio />
      <div className="aplicacion-contenedor">
        <Encabezado user={usuario} />

        <main className="aplicacion-principal">
          <Routes>
            <Route path="/" element={<PaginaInicio />} />
            <Route
              path="/catalogo"
              element={<PaginaCatalogo />}
            />
            <Route
              path="/producto/:id"
              element={<PaginaDetalleProducto user={usuario} />}
            />
            <Route
              path="/carrito"
              element={<PaginaCarrito key={usuario?.id} usuario={usuario} alVencerSesion={() => actualizarUsuario(null)} />}
            />
            <Route path="/favoritos" element={<PaginaFavoritos />} />
            <Route path="/configurador" element={<PaginaConfigurador />} />
            <Route path="/ayuda" element={<PaginaAyuda />} />
            <Route path="/contacto" element={<PaginaContacto />} />
            <Route path="/perfil/pedidos/:pedidoId" element={<PaginaPerfil key={usuario?.id} user={usuario} onSessionChange={actualizarUsuario} />} />
            <Route
              path="/perfil/:section?"
              element={<PaginaPerfil key={usuario?.id} user={usuario} onSessionChange={actualizarUsuario} alEliminarCuenta={confirmarCuentaEliminada} />}
            />
            <Route
              path="/acceso"
              element={<PaginaAcceso user={usuario} onSessionChange={actualizarUsuario} />}
            />
            {Object.keys(titulosLegales).map(pagina => (
              <Route key={pagina} path={`/${pagina}`} element={<PaginaLegal page={pagina} />} />
            ))}
            <Route path="*" element={<div className="contenedor no-encontrado"><h1>No encontramos esta página</h1><p>Puede que el enlace haya cambiado.</p><Link to="/catalogo" className="boton boton-principal">Volver al catálogo</Link></div>} />
          </Routes>
        </main>

        <PieDePagina />
        <AvisoTemporal notice={aviso} onClose={() => { clearTimeout(temporizador.current); actualizarAviso(null); }} />
      </div>
      </ProveedorProductosGuardados>
    </BrowserRouter>
  );
}

