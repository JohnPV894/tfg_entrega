import { useState } from 'react';
import { Lock, Mail } from 'lucide-react';
import { solicitarConAutenticacion } from '../servicios/servicioAutenticacion';
import AvisoPrivacidad from '../componentes/comunes/AvisoPrivacidad';

export default function FormularioRecuperacion({ token, onBack, onReset }) {
  const [enviando, indicarEnviando] = useState(false);
  const [error, marcarError] = useState('');
  const [enviado, indicarEnvio] = useState(false);

  async function gestionarEnvio(event) {
    event.preventDefault();
    const valores = new FormData(event.currentTarget);
    const contrasena = valores.get('password');
    marcarError('');
    if (token && contrasena !== valores.get('passwordConfirmation')) {
      marcarError('Las contraseñas no coinciden.');
      return;
    }
    indicarEnviando(true);
    try {
      if (token) {
        await solicitarConAutenticacion('reset-password', { token, password: contrasena });
        onReset();
      } else {
        await solicitarConAutenticacion('forgot-password', { email: valores.get('email') });
        indicarEnvio(true);
      }
    } catch (error) {
      marcarError(error.message || 'No se pudo completar la solicitud.');
    } finally {
      indicarEnviando(false);
    }
  }

  return (
    <form className="acceso-formulario" onSubmit={gestionarEnvio}>
      <h1>{token ? 'Cambia tu contraseña' : 'Recupera tu contraseña'}</h1>
      {enviado ? (
        <p role="status">Si existe una cuenta con ese correo, recibirás un enlace para cambiar la contraseña.</p>
      ) : token ? (
        <>
          <label className="acceso-campo">
            <span>Nueva contraseña</span>
            <div className="acceso-entrada-marco">
              <Lock size={17} />
              <input name="password" type="password" placeholder="••••••••" minLength={8} maxLength={64} autoComplete="new-password" required />
            </div>
          </label>
          <label className="acceso-campo">
            <span>Repetir contraseña</span>
            <div className="acceso-entrada-marco">
              <Lock size={17} />
              <input name="passwordConfirmation" type="password" placeholder="••••••••" minLength={8} maxLength={64} autoComplete="new-password" required />
            </div>
          </label>
        </>
      ) : (
        <label className="acceso-campo">
          <span>Correo electrónico</span>
          <div className="acceso-entrada-marco">
            <Mail size={17} />
            <input name="email" type="email" placeholder="nombre@correo.es" maxLength={254} autoComplete="email" required />
          </div>
        </label>
      )}
      {error && <p className="filtro-error" role="alert">{error}</p>}
      {!enviado && (
        <>
          <AvisoPrivacidad>Usamos estos datos para gestionar la recuperación de tu cuenta.</AvisoPrivacidad>
          <button type="submit" className="boton boton-principal acceso-enviar-boton" disabled={enviando}>
            {enviando ? 'Un momento…' : token ? 'Guardar contraseña' : 'Enviar enlace'}
          </button>
        </>
      )}
      <div className="acceso-opciones-fila">
        <button type="button" className="acceso-recuperar-boton" onClick={onBack} disabled={enviando}>
          {token ? 'Solicitar un enlace nuevo' : 'Volver a iniciar sesión'}
        </button>
      </div>
    </form>
  );
}
