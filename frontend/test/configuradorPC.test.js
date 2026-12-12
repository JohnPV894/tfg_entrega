import assert from 'node:assert/strict';
import test from 'node:test';
import { agruparPiezas, conflictoPC, datosPendientesPC, piezasPropias } from '../src/utilidades/configuradorPC.js';

const pieza = (nombre, subcategoria) => ({ name: nombre, subcategory: subcategoria, price: 100 });
const catalogo = agruparPiezas([
  pieza('Intel Core i5-12400F Box', 'Procesadores'),
  pieza('Intel Core i5-14400F Box', 'Procesadores'),
  pieza('AMD Ryzen 5 5600', 'Procesadores'),
  pieza('MSI MAG B650M MORTAR WIFI', 'Placas Base'),
  pieza('NVIDIA GeForce RTX 4060 8 GB', 'Tarjetas Gráficas'),
  pieza('NVIDIA GeForce RTX 4070 SUPER 12 GB', 'Tarjetas Gráficas'),
  pieza('NVIDIA GeForce RTX 4080 SUPER 16 GB', 'Tarjetas Gráficas'),
  pieza('MSI GeForce RTX 3060 Ventus 2X 12G OC', 'Tarjetas Gráficas'),
  pieza('MSI GeForce RTX 4060 Ventus 2X Black 8G OC', 'Tarjetas Gráficas'),
  pieza('MSI GeForce RTX 5060 8G Ventus 2X OC', 'Tarjetas Gráficas'),
  pieza('Corsair RM650e', 'Fuentes de Alimentación'),
  pieza('Corsair RM750e', 'Fuentes de Alimentación'),
]);

test('rechaza procesadores AM4 y LGA1700 con placas AM5', () => {
  for (const procesador of catalogo.procesador) {
    assert.match(conflictoPC({ procesador, placa: catalogo.placa[0] }), /placa base usa AM5/);
  }
});

test('un procesador Intel admite DDR4 o DDR5 según la placa propia', () => {
  for (const procesador of catalogo.procesador.slice(0, 2)) {
    for (const memoria of piezasPropias.memoria) {
      const placa = piezasPropias.placa.find(({ datos }) =>
        datos.socket === 'LGA1700' && datos.memoria === memoria.datos.memoria);
      assert.equal(conflictoPC({ procesador, placa, memoria }), '');
      assert.match(conflictoPC({
        procesador, placa, memoria: piezasPropias.memoria.find(otra => otra !== memoria),
      }), /La placa base necesita/);
      assert.deepEqual(datosPendientesPC({ procesador, placa, memoria }), []);
    }
  }
});

test('reconoce la potencia recomendada del catálogo y rechaza una fuente insuficiente', () => {
  assert.deepEqual(catalogo.grafica.map(({ datos }) => datos.potenciaRecomendada), [550, 650, 750, 550, 550, 550]);
  const grafica = catalogo.grafica[2];
  assert.match(conflictoPC({ grafica, fuente: catalogo.fuente[0] }), /750 W.*650 W/);
  assert.equal(conflictoPC({ grafica, fuente: catalogo.fuente[1] }), '');
});

test('avisa cuando faltan datos de un componente sin adjudicarle valores', () => {
  const { grafica: [grafica] } = agruparPiezas([pieza('Otro modelo', 'Tarjetas Gráficas')]);
  assert.equal(conflictoPC({ grafica, fuente: catalogo.fuente[0] }), '');
  assert.deepEqual(datosPendientesPC({ grafica }), ['Tarjeta gráfica (potencia recomendada de la fuente)']);
});
