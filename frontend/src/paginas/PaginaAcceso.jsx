import { useState } from 'react';
import { Link, Navigate, useLocation, useNavigate } from 'react-router-dom';
import {
  ChevronRight,
  Lock,
  Mail,
  ShieldCheck,
  User,
  UserPlus,
} from 'lucide-react';
import { solicitarConAutenticacion } from '../servicios/servicioAutenticacion';
import FormularioRecuperacion from './FormularioRecuperacion';
import AvisoPrivacidad from '../componentes/comunes/AvisoPrivacidad';
import MarcaBitUno from '../componentes/estructura/MarcaBitUno';
import './PaginaAcceso.css';

export default function PaginaAcceso({ user: usuario, onSessionChange: alCambiarSesion }) {
  const { hash, state: estado } = useLocation();
  const destino = estado?.volverAlCarrito ? '/carrito' : '/perfil';
  const navegar = useNavigate();
  const token = new URLSearchParams(hash.slice(1)).get('token');
  const recuperando = hash === '#recuperar';
  const [modo, cambiarModo] = useState('login');
  const [aviso, actualizarAviso] = useState('');

  function finalizarRestablecimiento() {
    alCambiarSesion(null);
    elegirModo('login');
    actualizarAviso('Contraseña actualizada. Ya puedes iniciar sesión.');
    navegar('/acceso', { replace: true });
  }

  function salirDeRecuperacion() {
    if (recuperando && usuario) {
      navegar(destino, { replace: true });
      return;
    }
    elegirModo(token ? 'forgot' : 'login');
    if (token || recuperando) navegar('/acceso', { replace: true });
  }
  const [errorFormulario, marcarErrorFormulario] = useState('');
  const [enviando, indicarEnviando] = useState(false);

  function elegirModo(nextMode) {
    cambiarModo(nextMode);
    actualizarAviso('');
    marcarErrorFormulario('');
  }

  async function gestionarEnvio(event) {
    event.preventDefault();
    const formulario = event.currentTarget;
    const valores = new FormData(formulario);
    const contrasena = valores.get('password');
    if (modo === 'register' && contrasena !== valores.get('passwordConfirmation')) {
      marcarErrorFormulario('Las contraseñas no coinciden.');
      return;
    }

    indicarEnviando(true);
    marcarErrorFormulario('');
    try {
      const cuenta = await solicitarConAutenticacion(modo, {
        name: valores.get('name'),
        email: valores.get('email'),
        password: contrasena,
        remember: valores.get('remember') === 'on',
      });
      formulario.reset();
      alCambiarSesion(cuenta);
      navegar(destino, { replace: true });
    } catch (error) {
      marcarErrorFormulario(error.message || 'No se pudo iniciar la sesión.');
    } finally {
      indicarEnviando(false);
    }
  }

  if (usuario && !token && !recuperando && modo !== 'forgot') return <Navigate to={destino} replace />;

  return (
    <div className="acceso-pagina">
      <div className="contenedor">
        <nav className="ruta" aria-label="Ruta de navegación">
          <Link to="/">Inicio</Link>
          <ChevronRight size={14} aria-hidden="true" />
          <span aria-current="page">Acceso de clientes</span>
        </nav>

        <div className="acceso-contenedor">
          <aside className="acceso-informacion-panel" aria-label="Tu cuenta en BitUno">
            <ul className="acceso-beneficios">
              <li>
                <User size={48} strokeWidth={1.5} aria-hidden="true" />
                <div>
                  <h2>Un acceso para tu cuenta</h2>
                  <p>Regístrate con tu correo y vuelve a entrar cuando lo necesites.</p>
                </div>
              </li>
              <li>
                <ShieldCheck size={48} strokeWidth={1.5} aria-hidden="true" />
                <div>
                  <h2>Tu sesión, a tu medida</h2>
                  <p>Puedes mantenerla abierta en tu equipo o cerrarla desde tu cuenta.</p>
                </div>
              </li>
            </ul>
          </aside>

          <div className="acceso-formulario-tarjeta">
            <MarcaBitUno className="acceso-logo" />
            {token || recuperando || modo === 'forgot' ? (
              <FormularioRecuperacion key={token || 'forgot'} token={token} onBack={salirDeRecuperacion} onReset={finalizarRestablecimiento} />
            ) : usuario === undefined ? (
              <p role="status">Comprobando sesión…</p>
            ) : (
              <>
                <div className="acceso-pestanas" role="tablist">
                  <button
                    type="button"
                    role="tab"
                    aria-selected={modo === 'login'}
                    className={`acceso-pestana ${modo === 'login' ? 'esta-activo' : ''}`}
                    disabled={enviando} onClick={() => elegirModo('login')}
                  >
                    <User size={16} />
                    <span>Iniciar sesión</span>
                  </button>
                  <button
                    type="button"
                    role="tab"
                    aria-selected={modo === 'register'}
                    className={`acceso-pestana ${modo === 'register' ? 'esta-activo' : ''}`}
                    disabled={enviando} onClick={() => elegirModo('register')}
                  >
                    <UserPlus size={16} />
                    <span>Crear cuenta</span>
                  </button>
                </div>

                <form className="acceso-formulario" key={modo} onSubmit={gestionarEnvio}>
                  {modo === 'register' && (
                    <label className="acceso-campo">
                      <span>Nombre completo</span>
                      <div className="acceso-entrada-marco">
                        <User size={17} />
                        <input name="name" type="text" placeholder="Tu nombre" required minLength={2} maxLength={120} autoComplete="name" />
                      </div>
                    </label>
                  )}

                  <label className="acceso-campo">
                    <span>Correo electrónico</span>
                    <div className="acceso-entrada-marco">
                      <Mail size={17} />
                      <input name="email" type="email" placeholder="nombre@correo.es" required maxLength={254} autoComplete="email" />
                    </div>
                  </label>

                  <label className="acceso-campo">
                    <span>Contraseña</span>
                    <div className="acceso-entrada-marco">
                      <Lock size={17} />
                      <input name="password" type="password" placeholder="••••••••" required minLength={8} maxLength={64} autoComplete={modo === "login" ? "current-password" : "new-password"} />
                    </div>
                  </label>

                  {modo === 'register' && (
                    <label className="acceso-campo">
                      <span>Repetir contraseña</span>
                      <div className="acceso-entrada-marco">
                        <Lock size={17} />
                        <input name="passwordConfirmation" type="password" placeholder="••••••••" required minLength={8} maxLength={64} autoComplete="new-password" />
                      </div>
                    </label>
                  )}

                  <div className="acceso-opciones-fila">
                    {modo === 'login' && (
                    <label className="acceso-verificacion">
                      <input type="checkbox" name="remember" />
                      <span>Recordar sesión en este equipo durante 30 días</span>
                    </label>
                    )}
                    {modo === 'login' && (
                      <button
                        type="button"
                        className="acceso-recuperar-boton"
                        onClick={() => elegirModo('forgot')} disabled={enviando}
                      >
                        ¿Olvidaste la clave?
                      </button>
                    )}
                  </div>

                  <AvisoPrivacidad>
                    {modo === 'register' ? 'Usamos estos datos para crear tu cuenta y enviarte correos de servicio.' : 'Usamos tus datos para verificar el acceso y mantener tu sesión.'}
                  </AvisoPrivacidad>
                  {aviso && <p role="status">{aviso}</p>}
                  {errorFormulario && <p role="alert" className="filtro-error">{errorFormulario}</p>}
                  <button type="submit" className="boton boton-principal acceso-enviar-boton" disabled={enviando}>
                    {enviando ? 'Un momento…' : modo === 'login' ? 'Entrar' : 'Registrarme'}
                  </button>
                </form>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

