import { Router } from 'express';
import {
  comprobarEstado,
  obtenerImagen,
  obtenerProductoPorId,
  obtenerResenasProducto,
  obtenerProductos,
} from '../controladores/controladorProductos.js';
import { servirMiniaturaProducto } from '../controladores/vistaPreviaProducto.js';

const enrutador = Router();

enrutador.get('/health', comprobarEstado);
enrutador.get('/products', obtenerProductos);
enrutador.get('/products/:id/image', obtenerImagen);
enrutador.get('/products/:id/miniatura', servirMiniaturaProducto);
enrutador.get('/products/:id/reviews', obtenerResenasProducto);
enrutador.get('/products/:id', obtenerProductoPorId);

export default enrutador;
