import 'dotenv/config';
import { iniciarReintentosFacturas } from './servicios/servicioPedidos.js';
import aplicacion from './aplicacion.js';

const PUERTO = process.env.PORT || 5000;

aplicacion.listen(PUERTO, process.env.COREBYTE_BIND_HOST || undefined, () => {
  iniciarReintentosFacturas();
  console.log(`API BitUno escuchando en http://localhost:${PUERTO}`);
});
