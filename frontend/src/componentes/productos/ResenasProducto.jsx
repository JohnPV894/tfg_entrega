import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Star } from 'lucide-react';
import EstrellasCalificacion from '../comunes/EstrellasCalificacion';
import AvisoPrivacidad from '../comunes/AvisoPrivacidad';
import { solicitarJsonConAutenticacion } from '../../servicios/servicioAutenticacion';
import { consultarResenasProducto } from '../../servicios/servicioProductos';
import './ResenasProducto.css';

const estrellas = [1, 2, 3, 4, 5];
const etiquetaEstrella = valor => valor === 1 ? '1 estrella' : `${valor} estrellas`;
const formatearNumero = new Intl.NumberFormat('es-ES');
const formatearFecha = new Intl.DateTimeFormat('es-ES', { dateStyle: 'long' });

export default function ResenasProducto({ id, user: usuario, onSummary }) {
  const [pagina, cambiarPagina] = useState(null);
  const [recargar, solicitarRecarga] = useState(0);
  const [errorCarga, marcarErrorCarga] = useState('');
  const [cargandoMas, indicarCargaAdicional] = useState(false);
  const [calificacion, calificar] = useState(0);
  const [comentario, actualizarComentario] = useState('');
  const [tieneResena, marcarResena] = useState(false);
  const [listo, indicarListo] = useState(false);
  const [guardando, indicarGuardado] = useState(false);
  const [avisoRespuesta, mostrarRespuesta] = useState(null);
  const rutaApi = `reviews/${encodeURIComponent(id)}`;
  const idUsuario = usuario?.id;

  useEffect(() => {
    const controlador = new AbortController();
    marcarErrorCarga('');
    consultarResenasProducto(id, 0, controlador.signal).then(resultado => {
      if (controlador.signal.aborted) return;
      cambiarPagina(resultado);
      onSummary(id, resultado.summary);
    }).catch(error => {
      if (!controlador.signal.aborted) marcarErrorCarga(error.message);
    });
    return () => controlador.abort();
  }, [id, recargar, onSummary]);

  useEffect(() => {
    if (!idUsuario) return;
    const controlador = new AbortController();
    indicarListo(false);
    solicitarJsonConAutenticacion(rutaApi, undefined, controlador.signal).then(({ review }) => {
      if (controlador.signal.aborted) return;
      marcarResena(Boolean(review));
      calificar(review?.rating ?? 0);
      actualizarComentario(review?.comment ?? '');
      indicarListo(true);
    }).catch(error => {
      if (!controlador.signal.aborted) mostrarRespuesta({ error: true, text: error.message });
    });
    return () => controlador.abort();
  }, [rutaApi, idUsuario]);

  async function cargarMas() {
    indicarCargaAdicional(true);
    marcarErrorCarga('');
    try {
      const siguiente = await consultarResenasProducto(id, pagina.nextOffset);
      cambiarPagina(actual => ({ ...siguiente, reviews: [...actual.reviews, ...siguiente.reviews] }));
      onSummary(id, siguiente.summary);
    } catch (error) {
      marcarErrorCarga(error.message);
    } finally {
      indicarCargaAdicional(false);
    }
  }

  async function enviarFormulario(event) {
    event.preventDefault();
    indicarGuardado(true);
    mostrarRespuesta(null);
    try {
      await solicitarJsonConAutenticacion(rutaApi, { rating: calificacion, comment: comentario });
      marcarResena(true);
      mostrarRespuesta({ text: 'Guardamos tu reseña.' });
      solicitarRecarga(actual => actual + 1);
    } catch (error) {
      mostrarRespuesta({ error: true, text: error.message });
    } finally {
      indicarGuardado(false);
    }
  }

  const resumen = pagina?.summary;
  return (
    <section className="producto-resenas" aria-labelledby="product-reviews-title">
      <div className="producto-resenas__resumen">
        <h2 id="product-reviews-title">Valoraciones y reseñas</h2>
        {resumen && (
          <>
            <EstrellasCalificacion rating={resumen.rating} reviewsCount={resumen.reviewsCount} />
            <p>{formatearNumero.format(resumen.reviewsCount)} {resumen.reviewsCount === 1 ? 'reseña' : 'reseñas'}</p>
            <ul className="producto-resenas__distribucion">
              {[...estrellas].reverse().map(valor => {
                const conteo = resumen.distribution[valor - 1];
                const porcentaje = resumen.reviewsCount ? Math.round(conteo * 100 / resumen.reviewsCount) : 0;
                return (
                  <li key={valor}>
                    <span>{etiquetaEstrella(valor)}</span>
                    <meter min="0" max="100" value={porcentaje} aria-label={etiquetaEstrella(valor)} />
                    <span>{porcentaje} %</span>
                  </li>
                );
              })}
            </ul>
          </>
        )}
        {!pagina && !errorCarga && <p role="status">Cargando reseñas…</p>}
      </div>
      <div className="producto-resenas__contenido">
        {usuario ? (
          <form onSubmit={enviarFormulario} className="producto-resenas__formulario">
            <fieldset disabled={!listo || guardando || cargandoMas}>
              <legend>{tieneResena ? 'Edita tu reseña' : 'Califica este producto'}</legend>
              <div className="producto-resenas__selector">
                {estrellas.map(valor => (
                  <label key={valor}>
                    <input type="radio" name="rating" value={valor} required
                      aria-label={etiquetaEstrella(valor)} checked={calificacion === valor}
                      onChange={() => calificar(valor)} />
                    <Star size={26} fill={valor <= calificacion ? 'currentColor' : 'none'} aria-hidden="true" />
                  </label>
                ))}
              </div>
              <label htmlFor="review-comment">Comentario (opcional)</label>
              <textarea id="review-comment" rows={3} maxLength={1000} value={comentario}
                onChange={event => actualizarComentario(event.target.value)} />
              <AvisoPrivacidad>Tu reseña, nombre de pila y fecha serán públicos si publicas un comentario.</AvisoPrivacidad>
              <button type="submit" className="boton boton-principal">
                {guardando ? 'Guardando…' : 'Guardar reseña'}
              </button>
            </fieldset>
            {avisoRespuesta && <p role={avisoRespuesta.error ? 'alert' : 'status'}>{avisoRespuesta.text}</p>}
          </form>
        ) : usuario === null && <p><Link to="/acceso">Inicia sesión</Link> para valorar este producto.</p>}
        <h3>Comentarios</h3>
        <p>Las reseñas proceden de cuentas registradas. BitUno no verifica que hayan comprado el producto.</p>
        {pagina && !pagina.reviews.length && <p>Todavía no hay comentarios.</p>}
        {pagina?.reviews.map((review, indice) => (
          <article className="producto-resenas__comentario" key={indice}>
            <header className="producto-resenas__autor">
              <span className="producto-resenas__avatar" aria-hidden="true">
                {Array.from(review.author)[0]?.toLocaleUpperCase('es-ES')}
              </span>
              <strong>{review.author}</strong>
            </header>
            <div className="producto-resenas__titulo">
              <span className="producto-resenas__estrellas" role="img" aria-label={`${review.rating} de 5 estrellas`}>
                {estrellas.map(valor => (
                  <Star key={valor} size={16} fill={valor <= review.rating ? 'currentColor' : 'none'} aria-hidden="true" />
                ))}
              </span>
            </div>
            <time dateTime={review.updatedAt}>{formatearFecha.format(new Date(review.updatedAt))}</time>
            {review.comment && <p>{review.comment}</p>}
          </article>
        ))}
        {pagina?.nextOffset != null && (
          <button type="button" className="boton boton-contorno" onClick={cargarMas} disabled={cargandoMas || guardando}>
            {cargandoMas ? 'Cargando…' : 'Ver más comentarios'}
          </button>
        )}
        {errorCarga && (
          <div role="alert">
            <p>{errorCarga}</p>
            {!pagina && <button type="button" className="boton boton-contorno" onClick={() => solicitarRecarga(valor => valor + 1)}>Reintentar</button>}
          </div>
        )}
      </div>
    </section>
  );
}
