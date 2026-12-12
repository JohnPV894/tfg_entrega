import { useEffect, useRef, useState } from 'react';
import { CreditCard, Plus, X } from 'lucide-react';
import { solicitarJsonConAutenticacion } from '../servicios/servicioAutenticacion';
import { limpiarPreferenciaAnterior, tarjetasDisponibles } from '../utilidades/preferenciaDePago';
import './PreferenciaPago.css';

export function usarTarjeta(usuario) {
  const [tarjeta, cambiarTarjeta] = useState(null);
  const [error, indicarError] = useState('');
  const [cargando, indicarCarga] = useState(true);
  useEffect(() => {
    const controlador = new AbortController();
    cambiarTarjeta(null);
    limpiarPreferenciaAnterior(usuario);
    if (!usuario?.id) {
      indicarCarga(false);
      return;
    }
    indicarCarga(true);
    indicarError('');
    solicitarJsonConAutenticacion('profile/pago', undefined, controlador.signal)
      .then(datos => {
        if (!controlador.signal.aborted) cambiarTarjeta(datos.tarjeta);
      })
      .catch(() => {
        if (!controlador.signal.aborted) indicarError('No pudimos consultar tu tarjeta.');
      })
      .finally(() => {
        if (!controlador.signal.aborted) indicarCarga(false);
      });
    return () => controlador.abort();
  }, [usuario?.id]);

  async function actualizar(datos) {
    const resultado = await solicitarJsonConAutenticacion('profile/pago', datos);
    cambiarTarjeta(resultado.tarjeta);
    indicarError('');
    return resultado.tarjeta;
  }
  return { tarjeta, actualizar, cargando, error };
}

export function FormularioTarjeta({ actualizar, tarjeta, alGuardar, deshabilitado }) {
  const ventana = useRef(null);
  const [error, indicarError] = useState('');
  const [guardando, indicarGuardado] = useState(false);

  async function guardar(evento) {
    evento.preventDefault();
    const datos = new FormData(evento.currentTarget);
    indicarGuardado(true);
    indicarError('');
    try {
      const nueva = await actualizar(Object.fromEntries(datos));
      alGuardar?.(nueva);
      ventana.current.close();
    } catch (fallo) {
      indicarError(fallo.message);
    } finally {
      indicarGuardado(false);
    }
  }

  return <>
    <button className="boton boton-contorno" type="button" disabled={deshabilitado}
      onClick={() => ventana.current.showModal()}>
      <Plus size={18} /> {tarjeta ? 'Cambiar tarjeta' : 'Agregar tarjeta'}
    </button>
    <dialog className="pago-ventana" ref={ventana} aria-labelledby="titulo-tarjeta"
      onCancel={evento => { if (guardando) evento.preventDefault(); }}
      onClose={() => { ventana.current.querySelector('form').reset(); indicarError(''); }}>
      <form onSubmit={guardar} autoComplete="off">
        <header>
          <CreditCard size={24} />
          <h2 id="titulo-tarjeta">{tarjeta ? 'Cambiar tarjeta' : 'Agregar tarjeta'}</h2>
          <button type="button" aria-label="Cerrar" disabled={guardando} onClick={() => ventana.current.close()}><X /></button>
        </header>
        <label>Titular de la tarjeta
          <input name="titular" required minLength={2} maxLength={80} placeholder="Nombre y apellidos" />
        </label>
        <label>Tarjeta de prueba
          <select name="marca" required defaultValue="">
            <option disabled value="">Selecciona una tarjeta</option>
            <option value="visa">Visa · 4242 4242 4242 4242</option>
            <option value="mastercard">Mastercard · 5555 5555 5555 4444</option>
          </select>
        </label>
        <div className="pago-fecha">
          <label>Vencimiento
            <input name="vencimiento" required inputMode="numeric" placeholder="MM/AA" maxLength={5}
              pattern="(0[1-9]|1[0-2])/[0-9]{2}" onInput={evento => {
                const campo = evento.currentTarget;
                const numeros = campo.value.replace(/\D/g, '').slice(0, 4);
                campo.value = numeros.length > 2 ? numeros.slice(0, 2) + '/' + numeros.slice(2) : numeros;
              }} />
          </label>

        </div>
        {error && <span role="alert">{error}</span>}
        <button type="submit" className="boton boton-principal" disabled={guardando}>
          {guardando ? 'Guardando…' : 'Guardar tarjeta'}
        </button>
      </form>
    </dialog>
  </>;
}

export default function PreferenciaPago({ usuario }) {
  const estado = usarTarjeta(usuario);
  const { tarjeta, actualizar, cargando, error } = estado;
  const [aviso, indicarAviso] = useState('');
  const [quitando, indicarRetiro] = useState(false);
  async function quitar() {
    indicarRetiro(true);
    try {
      await actualizar({ quitar: true });
      indicarAviso('Tarjeta eliminada.');
    } catch (fallo) {
      indicarAviso(fallo.message);
    } finally {
      indicarRetiro(false);
    }
  }
  return <>
    {tarjeta && <div className="perfil-tarjeta-guardada">
      <CreditCard size={22} />
      <div>
        <strong>{tarjetasDisponibles[tarjeta.marca]} •••• {tarjeta.ultimosDigitos}</strong>
        {tarjeta.vencimiento && <span>{tarjeta.titular} · Vence {tarjeta.vencimiento}</span>}
      </div>
      <button type="button" className="boton boton-contorno" disabled={quitando} onClick={quitar}>Quitar tarjeta</button>
    </div>}
    <FormularioTarjeta tarjeta={tarjeta} actualizar={actualizar} deshabilitado={cargando || quitando}
      alGuardar={() => indicarAviso('Tarjeta guardada.')} />
    <p role="status">{error || aviso}</p>
  </>;
}
