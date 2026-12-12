import { Link } from 'react-router-dom';

export default function AvisoPrivacidad({ children }) {
  const operador = import.meta.env.VITE_LEGAL_OPERATOR?.trim();
  return (
    <p className="privacidad-aviso">
      {operador && <><strong>Responsable:</strong> {operador}. </>}
      {children}{' '}
      Consulta tus derechos y el uso de tus datos en la <Link to="/politica-de-privacidad">política de privacidad</Link>.
    </p>
  );
}
