import { test } from 'node:test';
import assert from 'node:assert/strict';
import { filtrarProductos, leerFiltros, urlCategoria } from '../src/utilidades/catalogo.js';
const productos = [
 {id:'1',name:'Portátil Básico',sku:'LAP-1',brand:'A',category:'Ordenadores',subcategory:'Portátiles',description:'16 GB DDR5',price:100,stock:2},
 {id:'2',name:'Portátil Pro',sku:'LAP-2',brand:'B',category:'Ordenadores',subcategory:'Portátiles',description:'32 GB DDR5',price:200,stock:0},
 {id:'3',name:'Ratón USB',sku:'MOU-1',brand:'A',category:'Periféricos',subcategory:'Ratones',description:'Óptico',price:10,stock:5},
];
const aplicar = consulta => filtrarProductos(productos, leerFiltros(new URLSearchParams(consulta))).map(p=>p.id);
test('la búsqueda combina palabras e ignora acentos y mayúsculas',()=>{assert.deepEqual(aplicar('q=PORTATIL+DDR5'),['1','2']);assert.deepEqual(aplicar('q=lap-2'),['2']);assert.deepEqual(aplicar('q=inexistente'),[]);});
test('combina categoría, marcas, límites de precio inclusivos, existencias y especificaciones',()=>{assert.deepEqual(aplicar('category=Ordenadores&brand=A&min=100&max=100&stock=1&spec=DDR5'),['1']);assert.deepEqual(aplicar('category=Ordenadores&brand=B&stock=1'),[]);assert.deepEqual(aplicar('min=200&max=100'),[]);});
test('incluye todos los productos con filtros vacíos e ignora números inválidos',()=>{assert.deepEqual(aplicar(''),['1','2','3']);assert.deepEqual(aplicar('min=abc'),['1','2','3']);});
test('ordenar conserva el catálogo original',()=>{assert.deepEqual(aplicar('sort=precio-asc'),['3','1','2']);assert.deepEqual(aplicar('sort=precio-desc'),['2','1','3']);assert.deepEqual(productos.map(p=>p.id),['1','2','3']);});
test('acepta cualquiera de las marcas y exige todas las especificaciones seleccionadas',()=>{assert.deepEqual(aplicar('brand=A&brand=B&spec=DDR5'),['1','2']);assert.deepEqual(aplicar('spec=DDR5&spec=32'),['2']);});
test('las URL de categorías conservan acentos y caracteres especiales',()=>{const u=new URL(urlCategoria('Ordenadores y Portátiles','SSD 2.5"'),'http://localhost');assert.equal(u.searchParams.get('category'),'Ordenadores y Portátiles');assert.equal(u.searchParams.get('subcategory'),'SSD 2.5"');});
