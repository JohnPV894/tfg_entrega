import { Info, X } from 'lucide-react';
import './AvisoTemporal.css';

export default function AvisoTemporal({ notice: aviso, onClose: alCerrar }) {
  if (!aviso) return null;

  return (
    <div className="aviso-temporal" role="status" aria-live="polite">
      <div className="aviso-temporal__icono">
        <Info size={18} />
      </div>
      <div className="aviso-temporal__contenido">
        <strong className="aviso-temporal__titulo">{aviso.title}</strong>
        <p className="aviso-temporal__mensaje">{aviso.message}</p>
      </div>
      <button
        type="button"
        className="aviso-temporal__cerrar"
        onClick={alCerrar}
        aria-label="Cerrar aviso"
      >
        <X size={16} />
      </button>
    </div>
  );
}

