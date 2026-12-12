import { useEffect, useState } from 'react';
import { Link, NavLink } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';
import { obtenerDatosLegales } from '../servicios/servicioProductos';
import './PaginaLegal.css';

const registro = import.meta.env.VITE_LEGAL_REGISTRATION?.trim();

export const titulosLegales = {
  'aviso-legal': 'Aviso legal',
  'politica-de-privacidad': 'Política de privacidad',
  'politica-de-cookies': 'Política de cookies',
};

function CorreoContacto({ correo: email }) {
  return email ? <a href={`mailto:${email}`}>{email}</a> : 'Pendiente de configurar';
}

function AvisoLegal({ datos: { titular, domicilio, nif, correo } }) {
  return (
    <>
      <p>BitUno ofrece un catálogo de informática. Puedes guardar productos, registrar pedidos y elegir una preferencia de pago desde tu cuenta.</p>
      <h2>Titular y contacto</h2>
      <dl>
        <dt>Titular</dt><dd>{titular || 'Pendiente de configurar'}</dd>
        <dt>Domicilio</dt><dd>{domicilio || 'Pendiente de configurar'}</dd>
        <dt>NIF</dt><dd>{nif || 'Pendiente de configurar'}</dd>
        <dt>Correo de contacto</dt><dd><CorreoContacto correo={correo} /></dd>
        {registro && <><dt>Datos registrales</dt><dd>{registro}</dd></>}
      </dl>
      <h2>Uso del sitio</h2>
      <p>Usa la web de forma lícita y respeta los derechos de otras personas al publicar comentarios. Las marcas conservan la titularidad que les corresponda. Dolibarr se distribuye bajo su propia licencia.</p>
      <h2>Reseñas y calificaciones</h2>
      <p>Cada cuenta puede guardar una puntuación de una a cinco estrellas por producto y añadir un comentario. La media incluye las puntuaciones con y sin comentario. El inicio de sesión identifica la cuenta que publica, pero BitUno no comprueba si esa persona compró o utilizó el producto.</p>
    </>
  );
}

function PoliticaPrivacidad({ datos: { titular, domicilio, correo } }) {
  return (
    <>
      <h2>Responsable del tratamiento</h2>
      <p>{titular || 'Pendiente de configurar'}{domicilio && `, ${domicilio}`}. Correo de privacidad: <CorreoContacto correo={correo} />.</p>
      <h2>Datos, finalidades y base jurídica</h2>
      <ul>
        <li><strong>Cuenta y acceso.</strong> Usamos tu nombre, correo, contraseña protegida mediante un hash y datos de sesión para prestar el servicio de cuenta que solicitas. La misma finalidad incluye los correos de bienvenida y recuperación. Si agregas tu fecha de nacimiento, la guardamos como un dato privado de tu perfil. La base prevista es la prestación del servicio solicitado (artículo 6.1.b del RGPD).</li>
        <li><strong>Direcciones.</strong> Puedes guardar los datos de envío y de facturación para reutilizarlos en pedidos. La facturación incluye el móvil y los datos del titular. Si eliges autónomo o empresa, también se guarda el identificador fiscal correspondiente. La base prevista es la prestación de esta función a petición del usuario (artículo 6.1.b).</li>
        <li><strong>Carrito y favoritos.</strong> Cuando inicias sesión, guardamos en tu cuenta los productos que marcas como favoritos y los productos y cantidades de tu carrito para que puedas consultarlos desde otros dispositivos. Puedes quitar esos productos en cualquier momento. Las listas se eliminan al borrar tu cuenta.</li>
        <li><strong>Pedidos y solicitudes de devolución.</strong> Si confirmas un pedido, guardamos el correo de contacto, los datos de envío y facturación utilizados, los productos, el total, la opción de entrega y la preferencia de pago. También registramos la fecha si solicitas una devolución. La base prevista es la prestación de estas funciones a petición del usuario (artículo 6.1.b).</li>
        <li><strong>Reseñas.</strong> Cuando publicas, la puntuación y el comentario son visibles en el catálogo junto con la fecha. La ficha muestra el nick que elijas o, si lo dejas en blanco, tu nombre de pila. Tratamos esos datos para prestar la función de reseñas que solicitas (artículo 6.1.b). Evita incluir datos personales en el comentario.</li>
      </ul>
      <p>Para abrir una cuenta se necesitan nombre, correo y contraseña. La dirección y las reseñas son opcionales. Al elegir una preferencia de pago se registra el método seleccionado.</p>
      <h2>Destinatarios y servicios externos</h2>
      <p>Los comentarios publicados son accesibles desde las fichas. El envío de correos de cuenta usa el proveedor SMTP configurado en Dolibarr. El navegador solicita la fuente Inter a Google Fonts, lo que comunica a Google datos técnicos de la conexión, como la dirección IP.</p>
      <p>La identificación de los proveedores definitivos, sus ubicaciones y, en su caso, las garantías aplicables a transferencias internacionales deben confirmarse para el despliegue público.</p>
      <h2>Conservación</h2>
      <p>Las sesiones caducan a las 12 horas o a los 30 días si eliges recordarlas. Los enlaces de recuperación caducan a los 30 minutos. Puedes quitar las direcciones guardadas desde el perfil. Al eliminar la cuenta se borran sus datos de acceso, sesiones, direcciones guardadas y reseñas. Los datos de los pedidos ya registrados se conservan en el historial de gestión, desvinculados de la cuenta. Los plazos de supresión y copias de seguridad quedan pendientes de definir para el despliegue público.</p>
      <h2>Tus derechos</h2>
      <p>Puedes solicitar acceso, rectificación, supresión, limitación, oposición y portabilidad cuando procedan. Para ejercerlos, utiliza el correo del responsable cuando esté habilitado: <CorreoContacto correo={correo} />. También puedes presentar una reclamación ante la <a href="https://www.aepd.es/">Agencia Española de Protección de Datos</a>.</p>
      <p>Consulta la <Link to="/politica-de-cookies">política de cookies</Link> para saber qué se guarda en tu navegador.</p>
    </>
  );
}

function PoliticaCookies() {
  return (
    <>
      <p>BitUno utiliza una cookie propia para mantener el acceso y almacenamiento local para recuperar los productos que guardas. La aplicación no incorpora cookies de publicidad ni de analítica.</p>
      <h2>Qué se guarda en tu navegador</h2>
      <dl>
        <dt>Sesión · <code>bituno_session</code></dt>
        <dd>Se crea al identificarte y permite acceder a la cuenta. La sesión normal vence en el servidor a las 12 horas. Si marcas «Recordar sesión en este equipo», la cookie persistente y la sesión caducan a los 30 días. Cerrar sesión elimina la cookie e invalida la sesión.</dd>
        <dt>Favoritos y carrito · <code>bituno:saved-products</code></dt>
        <dd>Como invitado, el navegador conserva los identificadores de los productos y las cantidades del carrito hasta que los quitas, borras los datos del sitio o se guardan en tu cuenta al iniciar sesión. Las listas de la cuenta se guardan en el servidor y se sincronizan entre dispositivos.</dd>
        <dt>Tarjeta preferida · <code>bituno:preferencia-de-pago</code></dt>
        <dd>Se guardan el tipo de tarjeta y sus últimos cuatro dígitos. Puedes quitarla en Mi cuenta, en la sección Pago.</dd>
      </dl>
      <h2>Cómo gestionar estos datos</h2>
      <p>Puedes cerrar sesión, desmarcar «Recordar sesión» al volver a entrar, vaciar tus listas o borrar los datos del sitio desde los ajustes del navegador. Si bloqueas la cookie de sesión, no podrás mantener el acceso al perfil.</p>
      <p>La carga externa de tipografías se describe en la <Link to="/politica-de-privacidad">política de privacidad</Link>.</p>
    </>
  );
}

const contenido = {
  'aviso-legal': AvisoLegal,
  'politica-de-privacidad': PoliticaPrivacidad,
  'politica-de-cookies': PoliticaCookies,
};

export default function PaginaLegal({ page: pagina }) {
  const [datos, guardarDatos] = useState(null);
  const [error, guardarError] = useState(false);
  const usaDatosLegales = pagina !== 'politica-de-cookies';

  useEffect(() => {
    if (!usaDatosLegales) return;
    const solicitud = new AbortController();
    obtenerDatosLegales(solicitud.signal)
      .then((resultado) => { if (!solicitud.signal.aborted) guardarDatos(resultado); })
      .catch(() => { if (!solicitud.signal.aborted) guardarError(true); });
    return () => solicitud.abort();
  }, [usaDatosLegales]);

  const Contenido = contenido[pagina];
  const titulo = titulosLegales[pagina];
  return (
    <div className="legal-page">
      <header className="legal-pagina__encabezado">
        <div className="contenedor">
          <nav className="legal-pagina__ruta" aria-label="Ruta de navegación">
            <Link to="/">Inicio</Link><ChevronRight size={14} aria-hidden="true" />
            <span aria-current="page">{titulo}</span>
          </nav>
          <h1>{titulo}</h1>
        </div>
      </header>
      <div className="contenedor legal-pagina__distribucion">
        <nav className="legal-pagina__navegacion" aria-labelledby="legal-navigation-title">
          <h2 id="legal-navigation-title">Información legal</h2>
          <ul>
            {Object.entries(titulosLegales).map(([slug, etiqueta]) => (
              <li key={slug}>
                <NavLink to={`/${slug}`}>
                  {etiqueta}<ChevronRight size={16} aria-hidden="true" />
                </NavLink>
              </li>
            ))}
          </ul>
          <Link className="legal-pagina__contacto" to="/contacto">Contacto <ChevronRight size={16} aria-hidden="true" /></Link>
        </nav>
        <article className="legal-pagina__documento" aria-label={titulo}>
          {usaDatosLegales && !datos && (
            <p role="status">{error ? 'Los datos de contacto no están disponibles en este momento.' : 'Cargando datos de contacto…'}</p>
          )}
          <Contenido datos={datos ?? {}} />
        </article>
      </div>
    </div>
  );
}
