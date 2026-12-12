import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { ArrowUpRight, Clock3, Mail, MapPin, MessageCircle, MessageSquareText, Phone, Send } from 'lucide-react';
import { obtenerDatosLegales } from '../servicios/servicioProductos';
import './PaginaContacto.css';

function canalesDeContacto(datos) {
  const { correo, telefono, whatsapp, ubicacion, horario } = datos;
  return [
    { etiqueta: 'Correo electrónico', icono: Mail, valor: correo, enlace: correo && `mailto:${correo}` },
    { etiqueta: 'Teléfono', icono: Phone, valor: telefono, enlace: telefono && `tel:+${telefono.replace(/\D/g, '')}` },
    { etiqueta: 'WhatsApp', icono: MessageCircle, valor: whatsapp, enlace: whatsapp && `https://wa.me/${whatsapp.replace(/\D/g, '')}`, externo: true },
    { etiqueta: 'Ubicación', icono: MapPin, valor: ubicacion, enlace: ubicacion && `https://maps.google.com/?q=${encodeURIComponent(ubicacion)}`, externo: true },
    { etiqueta: 'Horario de atención', icono: Clock3, valor: horario },
  ].filter(canal => canal.valor);
}

export default function PaginaContacto() {
  const [datos, guardarDatos] = useState(null);
  const correo = datos?.correo;
  const canales = canalesDeContacto(datos ?? {});

  useEffect(() => {
    const solicitud = new AbortController();
    obtenerDatosLegales(solicitud.signal)
      .then(resultado => {
        if (!solicitud.signal.aborted) guardarDatos(resultado);
      })
      .catch(() => {
        if (!solicitud.signal.aborted) guardarDatos({});
      });
    return () => solicitud.abort();
  }, []);

  function prepararConsulta(evento) {
    evento.preventDefault();
    if (!correo) return;

    const campos = new FormData(evento.currentTarget);
    const asunto = encodeURIComponent(campos.get('motivo'));
    const cuerpo = encodeURIComponent([
      campos.get('mensaje').trim(),
      campos.get('nombre').trim(),
      campos.get('correo').trim(),
    ].join('\r\n\r\n'));
    window.location.href = `mailto:${correo}?subject=${asunto}&body=${cuerpo}`;
  }

  return (
    <div className="contacto-pagina">
      <section className="contacto-portada">
        <div className="contenedor contacto-portada__interior">
          <div>
            <span className="antetitulo"><MessageSquareText size={15} aria-hidden="true" /> Hablemos</span>
            <h1>Estamos para ayudarte a elegir mejor.</h1>
            <p>Cuéntanos qué necesitas saber sobre compatibilidad, productos o tu próximo equipo.</p>
          </div>
          <div className="contacto-portada__lateral">
            <p>¿Ya hiciste un pedido?</p>
            <span className="contacto-portada__lateral-linea" />
            <Link to="/perfil/pedidos">Ver mis pedidos <ArrowUpRight size={16} aria-hidden="true" /></Link>
          </div>
        </div>
      </section>

      <section className="contenedor contacto-contenido">
        <div className="contacto-canales">
          <span className="antetitulo">Canales de contacto</span>
          <h2>Elige cómo<br />quieres hablar.</h2>
          <div className="contacto-canal-lista">
            {canales.map(({ etiqueta, icono: Icono, valor, enlace, externo }) => {
              const Fila = enlace ? 'a' : 'div';
              const destino = externo ? { target: '_blank', rel: 'noopener noreferrer' } : {};
              return (
                <Fila key={etiqueta} className="contacto-canal" href={enlace} {...destino}>
                  <span className="contacto-canal__icono"><Icono size={19} aria-hidden="true" /></span>
                  <span className="contacto-canal__texto"><small>{etiqueta}</small><strong>{valor}</strong></span>
                  {enlace && <ArrowUpRight size={17} aria-hidden="true" />}
                </Fila>
              );
            })}
            {canales.length === 0 && (
              <p role="status">{datos === null ? 'Cargando canales de contacto…' : 'Los canales de contacto no están disponibles en este momento.'}</p>
            )}
          </div>
        </div>
        <div className="contacto-formulario-tarjeta">
          <div className="contacto-formulario-tarjeta__encabezado">
            <h2>Envíanos un mensaje.</h2>
            <p>Cuéntanos lo necesario y te orientaremos.</p>
          </div>
          <form onSubmit={prepararConsulta}>
            <div className="contacto-formulario__fila">
              <label>Nombre<input name="nombre" autoComplete="name" placeholder="Tu nombre" required /></label>
              <label>Correo electrónico<input name="correo" type="email" autoComplete="email" placeholder="nombre@correo.com" required /></label>
            </div>
            <label>Motivo
              <select name="motivo">
                <option>Compatibilidad de componentes</option>
                <option>Consulta sobre el catálogo</option>
                <option>Consulta sobre un pedido</option>
                <option>Cuenta o acceso</option>
                <option>Privacidad y datos personales</option>
                <option>Otro tema</option>
              </select>
            </label>
            <label>Mensaje<textarea name="mensaje" rows="5" placeholder="¿En qué podemos ayudarte?" required /></label>
            <button type="submit" className="boton boton-principal" disabled={!correo}>
              <Send size={16} aria-hidden="true" /> Abrir en mi correo
            </button>
            <p className="contacto-formulario__nota">Podrás revisar y enviar tu consulta desde tu aplicación de correo.</p>
          </form>
        </div>
      </section>

      <section className="contenedor contacto-ayuda">
        <div><span className="antetitulo">También puedes consultar</span><h2>¿Buscas una respuesta rápida?</h2></div>
        <Link to="/ayuda" className="boton boton-contorno">Visitar el centro de ayuda <ArrowUpRight size={17} aria-hidden="true" /></Link>
      </section>
    </div>
  );
}
