import { AlertTriangle, Database, Loader2, RefreshCw } from 'lucide-react';
import './EstadosDeCarga.css';

export function EstadoCargando({ message: mensaje = 'Estamos cargando los productos.' }) {
  return (
    <div className="estado-tarjeta estado-tarjeta--cargando" role="status">
      <Loader2 size={32} className="estado-indicador" />
      <div>
        <h3 className="estado-tarjeta__titulo">Cargando catálogo</h3>
        <p className="estado-tarjeta__texto">{mensaje}</p>
      </div>
    </div>
  );
}

export function EstadoError({ message: mensaje, onRetry: alReintentar }) {
  return (
    <div className="estado-tarjeta estado-tarjeta--error" role="alert">
      <div className="estado-tarjeta__icono-marco">
        <AlertTriangle size={28} />
      </div>
      <div className="status-card__body">
        <h3 className="estado-tarjeta__titulo">No hemos podido cargar los productos</h3>
        <p className="estado-tarjeta__texto">Vuelve a intentarlo en unos instantes.</p>
        {mensaje && <details className="estado-tarjeta__ayuda"><summary>Detalles del error</summary><p>{mensaje}</p></details>}
        {alReintentar && (
          <button type="button" className="boton boton-principal" onClick={alReintentar}>
            <RefreshCw size={16} />
            Reintentar conexión
          </button>
        )}
      </div>
    </div>
  );
}

export function EstadoBaseVacia({ onRetry: alReintentar }) {
  return (
    <div className="estado-tarjeta estado-tarjeta--vacio">
      <div className="estado-tarjeta__icono-marco">
        <Database size={28} />
      </div>
      <div className="status-card__body">
        <h3 className="estado-tarjeta__titulo">Todavía no hay productos disponibles</h3>
        <p className="estado-tarjeta__texto">
          La conexión con Dolibarr está activa, pero no hay productos publicados para la venta.
        </p>
        <p className="estado-tarjeta__ayuda">
          Comprueba en Dolibarr que los productos estén marcados como disponibles para la venta.
        </p>
        {alReintentar && (
          <button type="button" className="boton boton-contorno" onClick={alReintentar}>
            <RefreshCw size={16} />
            Volver a consultar
          </button>
        )}
      </div>
    </div>
  );
}

