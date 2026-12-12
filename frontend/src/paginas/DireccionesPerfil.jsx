import { useEffect, useRef, useState } from 'react';
import { Plus, X } from 'lucide-react';
import CamposFacturacion from '../componentes/comunes/CamposFacturacion';
import AvisoPrivacidad from '../componentes/comunes/AvisoPrivacidad';
import { solicitarJsonConAutenticacion } from '../servicios/servicioAutenticacion';
import { camposEnvio } from '../utilidades/camposEnvio';
import { resumirEnvio, resumirFacturacion } from '../utilidades/direcciones';
import './DireccionesPerfil.css';

const secciones = [
  { tipo: 'envio', titulo: 'Direcciones de envío', nombre: 'de envío', resumir: resumirEnvio },
  { tipo: 'facturacion', titulo: 'Direcciones de facturación', nombre: 'de facturación', resumir: resumirFacturacion },
];

function DialogoDireccion({ editor, alCancelar, alGuardar }) {
  const dialogo = useRef(null);
  const [procesando, indicarProceso] = useState(false);
  const [error, mostrarError] = useState('');
  const { seccion, direccion, quitar } = editor;
  const titulo = quitar ? 'Quitar dirección' :
    `${direccion ? 'Editar' : 'Agregar'} dirección ${seccion.nombre}`;

  useEffect(() => {
    const elemento = dialogo.current;
    elemento.showModal();
    return () => elemento.close();
  }, []);

  function cancelar() {
    if (procesando) return;
    dialogo.current.close();
    alCancelar();
  }

  async function enviar(evento) {
    evento.preventDefault();
    const datos = Object.fromEntries(new FormData(evento.currentTarget));
    indicarProceso(true);
    mostrarError('');
    try {
      await alGuardar(datos);
      dialogo.current?.close();
      alCancelar();
    } catch (error) {
      mostrarError(error.message);
    } finally {
      indicarProceso(false);
    }
  }

  return <dialog ref={dialogo} className="direccion-dialogo" aria-labelledby="direccion-dialogo-titulo"
    onCancel={evento => { evento.preventDefault(); cancelar(); }}>
    <header>
      <h3 id="direccion-dialogo-titulo">{titulo}</h3>
      <button type="button" className="boton boton-contorno direccion-cerrar" aria-label="Cerrar"
        disabled={procesando} onClick={cancelar}><X size={18} aria-hidden="true" /></button>
    </header>
    <form onSubmit={enviar}>
      <fieldset className="perfil-entradas direccion-formulario" disabled={procesando}>
        {quitar ? <p>¿Quieres quitar la dirección {seccion.nombre} de {seccion.resumir(direccion).titular}?</p> : <>
          {direccion?.requiereActualizar && <p>Revisa los datos guardados y completa los campos de facturación.</p>}
          {seccion.tipo === 'facturacion' ? <CamposFacturacion inicial={direccion} permitirPredeterminada /> : <>
            {camposEnvio.map(({ name: nombre, label: etiqueta, ...atributos }) => <label key={nombre}>
              {etiqueta}<input name={nombre} defaultValue={direccion?.[nombre] ?? ''} {...atributos} />
            </label>)}
            <label className="direccion-predeterminada">
              <input type="checkbox" name="predeterminada" value="true" defaultChecked={direccion?.predeterminada} />
              Usar de forma predeterminada en futuras compras
            </label>
          </>}
          <AvisoPrivacidad>Guardamos esta dirección en tu perfil para que puedas reutilizarla en tus pedidos.</AvisoPrivacidad>
        </>}
        {error && <p role="alert">{error}</p>}
        <div className="perfil-acciones">
          <button type="button" className="boton boton-contorno" onClick={cancelar}>Cancelar</button>
          <button type="submit" className="boton boton-principal">
            {procesando ? 'Procesando…' : quitar ? 'Quitar dirección' : 'Guardar dirección'}
          </button>
        </div>
      </fieldset>
    </form>
  </dialog>;
}

export default function DireccionesPerfil({ direcciones, alActualizar, alVencerSesion }) {
  const [editor, abrirEditor] = useState(null);
  const [mensaje, mostrarMensaje] = useState('');

  function abrir(seccion, direccion = null, quitar = false) {
    mostrarMensaje('');
    abrirEditor({ seccion, direccion, quitar });
  }

  async function modificar(datos) {
    const { seccion, direccion, quitar } = editor;
    const ruta = `profile/direcciones/${seccion.tipo}${direccion ? `/${direccion.id}` : ''}${quitar ? '/quitar' : ''}`;
    try {
      const resultado = await solicitarJsonConAutenticacion(ruta, datos);
      alActualizar(seccion.tipo, resultado.direcciones);
      mostrarMensaje(quitar ? 'Dirección eliminada.' : 'Dirección guardada.');
    } catch (error) {
      if (error.status === 401) alVencerSesion();
      throw error;
    }
  }

  return <>
    {secciones.map(seccion => <section key={seccion.tipo} className="direcciones-seccion"
      aria-labelledby={`direcciones-${seccion.tipo}`}>
      <h3 id={`direcciones-${seccion.tipo}`}>{seccion.titulo}</h3>
      <ul className="direcciones-lista">
        <li>
          <button type="button" className="direccion-agregar" onClick={() => abrir(seccion)}>
            <Plus size={24} aria-hidden="true" />
            Agregar dirección {seccion.nombre}
          </button>
        </li>
        {direcciones[seccion.tipo].map(direccion => {
          const { titular, lineas, telefono } = seccion.resumir(direccion);
          return <li className="direccion-tarjeta" key={direccion.id}>
            {direccion.predeterminada && <p className="direccion-etiqueta">Predeterminada</p>}
            <address>
              <strong>{titular}</strong>
              {lineas.map((linea, indice) => <span key={indice}>{linea}</span>)}
              {telefono && <span>Teléfono {telefono}</span>}
            </address>
            {direccion.requiereActualizar && <p>Completa los datos de facturación.</p>}
            <div className="direccion-acciones">
              <button type="button" className="boton boton-contorno" onClick={() => abrir(seccion, direccion)}
                aria-label={`Editar dirección ${seccion.nombre} de ${titular}`}>Editar</button>
              <button type="button" className="boton boton-contorno" onClick={() => abrir(seccion, direccion, true)}
                aria-label={`Quitar dirección ${seccion.nombre} de ${titular}`}>Quitar</button>
            </div>
          </li>;
        })}
      </ul>
    </section>)}
    <div role="status">{mensaje}</div>
    {editor && <DialogoDireccion editor={editor} alCancelar={() => abrirEditor(null)} alGuardar={modificar} />}
  </>;
}
