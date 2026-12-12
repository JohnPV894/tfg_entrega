import { Star } from 'lucide-react';
import './EstrellasCalificacion.css';

export default function EstrellasCalificacion({ rating: calificacion = 4.5, reviewsCount = 0 }) {
  if (!reviewsCount) return <span className="calificacion-vacio">Sin opiniones</span>;
  const redondeado = Math.round(Number(calificacion) || 0);

  return (
    <div className="calificacion-estrellas" aria-label={`Valoración ${calificacion} de 5`}>
      <div className="calificacion-estrellas__iconos">
        {[1, 2, 3, 4, 5].map((starIndex) => (
          <Star
            key={starIndex}
            size={14}
            className={
              starIndex <= redondeado ? 'calificacion-estrella calificacion-estrella--llena' : 'calificacion-estrella'
            }
          />
        ))}
      </div>
      <span className="calificacion-estrellas__puntuacion">{Number(calificacion).toFixed(1)}</span>
      {reviewsCount > 0 && (
        <span className="calificacion-estrellas__conteo">({reviewsCount})</span>
      )}
    </div>
  );
}

