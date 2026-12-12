import { useEffect, useRef, useState } from 'react';
import { Link, Navigate, NavLink, useParams } from 'react-router-dom';
import { ChevronRight, CircleHelp, CreditCard, Eye, EyeOff, LogOut, Package, Truck, User } from 'lucide-react';
import { solicitarJsonConAutenticacion } from '../servicios/servicioAutenticacion';
import PreferenciaPago from './PreferenciaPago';
import AvisoPrivacidad from '../componentes/comunes/AvisoPrivacidad';
import PreguntasFrecuentes from '../componentes/comunes/PreguntasFrecuentes';
import { limpiarPreferenciaAnterior } from '../utilidades/preferenciaDePago';
import DireccionesPerfil from './DireccionesPerfil';
import PedidosPerfil from './PedidosPerfil';
import './PaginaPerfil.css';

const secciones = [
  ['pedidos', 'Pedidos', Package, 'Pedidos y devoluciones'],
  ['mi-cuenta', 'Mi cuenta', User, 'Datos de mi cuenta'],
  ['pago', 'Pago', CreditCard, 'Métodos de pago'],
  ['envio', 'Envío', Truck],
  ['ayuda', 'Ayuda', CircleHelp, 'Preguntas frecuentes'],
];



function CampoContrasena({ nombre, etiqueta, actual = false }) {
  const [visible, cambiarVisibilidad] = useState(false);
  const ayuda = actual ? undefined : `${nombre}-ayuda`;
  const Icono = visible ? EyeOff : Eye;

  return (
    <div className="cuenta-campo">
      <label htmlFor={nombre}>{etiqueta}</label>
      <div className="cuenta-contrasena">
        <input id={nombre} name={nombre} type={visible ? 'text' : 'password'}
          autoComplete={actual ? 'current-password' : 'new-password'}
          spellCheck={false} autoCapitalize="none" aria-describedby={ayuda} />
        <button type="button" onClick={() => cambiarVisibilidad(!visible)}
          aria-label={`${visible ? 'Ocultar' : 'Mostrar'} ${etiqueta.toLowerCase()}`}>
          <Icono size={18} aria-hidden="true" />
        </button>
      </div>
      {ayuda && <small id={ayuda}>Entre 8 y 64 caracteres.</small>}
    </div>
  );
}

export default function PaginaPerfil({ user: usuario, onSessionChange: alCambiarSesion, alEliminarCuenta }) {
  const { section: segmento, pedidoId } = useParams();
  const dialogoEliminar = useRef(null);
  const seccion = pedidoId ? 'pedidos' : segmento;
  const seccionActiva = secciones.find(([id]) => id === seccion);
  const [direcciones, actualizarDirecciones] = useState();

  const [errorCarga, marcarErrorCarga] = useState('');
  const [intento, cambiarIntento] = useState(0);
  const [ocupado, indicarOcupado] = useState('');
  const [avisoRespuesta, mostrarRespuesta] = useState({});
  const [versionCuenta, actualizarVersionCuenta] = useState(0);
  const idUsuario = usuario?.id;

  useEffect(() => {
    if (!idUsuario || seccion !== 'envio') return;
    const controlador = new AbortController();
    marcarErrorCarga('');
    solicitarJsonConAutenticacion('profile', undefined, controlador.signal).then(resultado => {
      if (controlador.signal.aborted) return;
      actualizarDirecciones(resultado.direcciones);

    }).catch(error => {
      if (controlador.signal.aborted) return;
      if (error.status === 401) alCambiarSesion(null);
      else marcarErrorCarga(error.message);
    });
    return () => controlador.abort();
  }, [idUsuario, alCambiarSesion, intento, seccion]);

  function enviarFormulario(seccion, rutaApi, mensaje, aplicar) {
    return async event => {
      event?.preventDefault();
      const cuerpoSolicitud = event ? Object.fromEntries(new FormData(event.currentTarget)) : {};
      indicarOcupado(seccion);
      mostrarRespuesta(anterior => ({ ...anterior, [seccion]: null }));
      try {
        const resultado = await solicitarJsonConAutenticacion(rutaApi, cuerpoSolicitud);
        aplicar(resultado);
        mostrarRespuesta(anterior => ({ ...anterior, [seccion]: { message: mensaje } }));
      } catch (error) {
        if (error.status === 401) alCambiarSesion(null);
        else mostrarRespuesta(anterior => ({ ...anterior, [seccion]: { error: true, message: error.message } }));
      } finally {
        indicarOcupado('');
      }
    };
  }

  function mensajePara(seccion) {
    const estado = avisoRespuesta[seccion];
    return estado?.message && <p role={estado.error ? 'alert' : 'status'}>{estado.message}</p>;
  }

  function cambiarDireccion(campo, direccion) {
    actualizarDirecciones(anteriores => ({ ...anteriores, [campo]: direccion }));
  }

  function errorDeCarga() {
    return <div role="alert">
      <p>{errorCarga}</p>
      <button type="button" className="boton boton-contorno" onClick={() => cambiarIntento(valor => valor + 1)}>Reintentar</button>
    </div>;
  }

  if (usuario === null) return <Navigate to="/acceso" replace />;
  if (usuario === undefined) return <p className="contenedor perfil-pagina" role="status">Comprobando sesión…</p>;
  if (!seccionActiva) return <Navigate to="/perfil/pedidos" replace />;

  const [, titulo, IconoSeccion, encabezado = titulo] = seccionActiva;

  return (
    <div className="contenedor perfil-pagina">
      <nav className="ruta" aria-label="Ruta de navegación">
        <Link to="/">Inicio</Link>
        <ChevronRight size={14} aria-hidden="true" />
        <Link to="/perfil">Mi perfil</Link>
        <ChevronRight size={14} aria-hidden="true" />
        {pedidoId ? <>
          <Link to="/perfil/pedidos">{titulo}</Link>
          <ChevronRight size={14} aria-hidden="true" />
          <span aria-current="page">Detalle del pedido</span>
        </> : <span aria-current="page">{titulo}</span>}
      </nav>
      <header className="perfil-encabezado">
        <div className="perfil-identidad">
          <span className="perfil-avatar"><User size={29} aria-hidden="true" /></span>
          <div><h1>Mi perfil</h1><p>Hola, {usuario.name}</p></div>
        </div>
        <button type="button" className="boton boton-contorno" disabled={Boolean(ocupado)}
          onClick={() => enviarFormulario('logout', 'logout', '', () => alCambiarSesion(null))()}>
          <LogOut size={17} aria-hidden="true" />{ocupado === 'logout' ? 'Cerrando sesión…' : 'Cerrar sesión'}
        </button>
      </header>
      {mensajePara('logout')}
      <div className="perfil-distribucion">
        <nav className="perfil-navegacion" aria-label="Secciones del perfil">
          {secciones.map(([id, title, Icono]) => (
            <NavLink key={id} to={`/perfil/${id}`}>
              <span className="perfil-navegacion-icono"><Icono size={18} aria-hidden="true" /></span>
              <span>{title}</span>
              <ChevronRight className="perfil-navegacion-flecha" size={15} aria-hidden="true" />
            </NavLink>
          ))}
        </nav>
        <section className="perfil-tarjeta" aria-label={pedidoId ? 'Detalle del pedido' : undefined}
          aria-labelledby={pedidoId ? undefined : 'perfil-seccion-titulo'}>
          {!pedidoId && <header className="perfil-tarjeta-encabezado">
            <span className="perfil-seccion-icono"><IconoSeccion size={23} aria-hidden="true" /></span>
            <h2 id="perfil-seccion-titulo">{encabezado}</h2>
          </header>}
          {seccion === 'pedidos' && <PedidosPerfil key={pedidoId ?? 'historial'} pedidoId={pedidoId} onSessionChange={alCambiarSesion} />}
          {seccion === 'mi-cuenta' && <div id="mi-cuenta">
            <form key={versionCuenta} onSubmit={enviarFormulario('account', 'profile/account', 'Cambios guardados.', resultado => {
              alCambiarSesion(resultado.user);
              actualizarVersionCuenta(version => version + 1);
            })}>
              <fieldset disabled={Boolean(ocupado)} className="perfil-entradas cuenta-datos" aria-label="Datos de mi cuenta">
                <label>Nombre de usuario
                  <input name="name" autoComplete="name" defaultValue={usuario.name} required minLength={2} maxLength={120} />
                </label>
                <label>Correo de acceso
                  <input name="email" type="email" autoComplete="username" value={usuario.email} readOnly />
                </label>
                <div className="cuenta-campo">
                  <label htmlFor="cuenta-nacimiento">Fecha de nacimiento</label>
                  <small id="cuenta-nacimiento-ayuda">Agregar tu fecha de nacimiento es opcional.</small>
                  <input id="cuenta-nacimiento" name="fechaNacimiento" type="date" autoComplete="bday"
                    defaultValue={usuario.fechaNacimiento ?? ''} max={new Date().toISOString().slice(0, 10)}
                    aria-describedby="cuenta-nacimiento-ayuda" />
                </div>
                <AvisoPrivacidad>Usamos tu nombre para identificar tu cuenta. Tu fecha de nacimiento es privada.</AvisoPrivacidad>
              </fieldset>
              <fieldset disabled={Boolean(ocupado)} className="perfil-entradas cuenta-contrasenas">
                <legend>Contraseña</legend>
                <CampoContrasena nombre="contrasenaActual" etiqueta="Contraseña actual" actual />
                <CampoContrasena nombre="contrasenaNueva" etiqueta="Nueva contraseña" />
                <CampoContrasena nombre="confirmarContrasena" etiqueta="Repetir contraseña" />
              </fieldset>
              <button type="submit" className="boton boton-principal cuenta-guardar" disabled={Boolean(ocupado)}>
                {ocupado === 'account' ? 'Guardando…' : 'Guardar'}
              </button>
            </form>
            {mensajePara('account')}
            <section className="cuenta-eliminar" aria-labelledby="cuenta-eliminar-titulo">
              <h3 id="cuenta-eliminar-titulo">Eliminar cuenta</h3>
              <p>Perderás el acceso y se eliminarán tus datos de cuenta, las direcciones guardadas y las reseñas.</p>
              <button type="button" className="boton boton-contorno cuenta-eliminar-accion" disabled={Boolean(ocupado)}
                onClick={() => dialogoEliminar.current.showModal()}>Eliminar mi cuenta</button>
              <dialog ref={dialogoEliminar} className="cuenta-dialogo" aria-labelledby="cuenta-confirmar-titulo"
                aria-describedby="cuenta-confirmar-aviso"
                onCancel={evento => { if (ocupado === 'eliminar') evento.preventDefault(); }}
                onClose={evento => {
                  evento.currentTarget.querySelector('form').reset();
                  mostrarRespuesta(anterior => ({ ...anterior, eliminar: null }));
                }}>
                <h3 id="cuenta-confirmar-titulo">¿Quieres eliminar tu cuenta?</h3>
                <p id="cuenta-confirmar-aviso">Esta acción es definitiva. Los datos de los pedidos ya registrados se conservan en el historial de gestión.</p>
                <form onSubmit={enviarFormulario('eliminar', 'profile/account/eliminar', '', () => {
                  limpiarPreferenciaAnterior(usuario);
                  alEliminarCuenta();
                })}>
                  <label className="cuenta-campo">Contraseña actual
                    <input type="password" name="contrasenaActual" autoComplete="current-password"
                      required minLength={8} maxLength={64} disabled={ocupado === 'eliminar'} />
                  </label>
                  {mensajePara('eliminar')}
                  <div className="cuenta-dialogo-acciones">
                    <button type="button" className="boton boton-contorno" disabled={ocupado === 'eliminar'}
                      onClick={() => dialogoEliminar.current.close()}>Cancelar</button>
                    <button type="submit" className="boton cuenta-eliminar-confirmar" disabled={ocupado === 'eliminar'}>
                      {ocupado === 'eliminar' ? 'Eliminando…' : 'Confirmar eliminación'}
                    </button>
                  </div>
                </form>
              </dialog>
            </section>
          </div>}
          {seccion === 'pago' && <div id="pago">
            <PreferenciaPago usuario={usuario} />
          </div>}
          {seccion === 'envio' && <div id="envio">
            {errorCarga ? errorDeCarga() : direcciones === undefined ? (
              <p role="status">Cargando direcciones…</p>
            ) : <DireccionesPerfil direcciones={direcciones} alActualizar={cambiarDireccion}
              alVencerSesion={() => alCambiarSesion(null)} />}
          </div>}
          {seccion === 'ayuda' && <PreguntasFrecuentes subsecciones />}
        </section>
      </div>
    </div>
  );
}
