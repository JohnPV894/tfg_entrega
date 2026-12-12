/**
 * Formatea un importe numérico en euros usando convención española.
 */
export function formatearPrecio(valor) {
  const numerico = Number(valor);
  if (Number.isNaN(numerico)) return '—';

  return new Intl.NumberFormat('es-ES', {
    style: 'currency',
    currency: 'EUR',
    maximumFractionDigits: numerico % 1 === 0 ? 0 : 2,
  }).format(numerico);
}

/**
 * Calcula el porcentaje de descuento visual cuando existe precio anterior mayor al actual.
 */
export function obtenerPorcentajeDescuento(price, precioAnterior) {
  const actual = Number(price);
  const anterior = Number(precioAnterior);

  if (!anterior || anterior <= actual || actual <= 0) {
    return 0;
  }

  return Math.round(((anterior - actual) / anterior) * 100);
}

export function resumirPrecios(articulos) {
  let base = 0;
  let subtotal = 0;
  for (const { product: producto, availableQuantity } of articulos) {
    if (!producto || !availableQuantity) continue;
    const precio = Math.round(producto.price * 100);
    const anterior = Math.round((producto.oldPrice ?? producto.price) * 100);
    base += Math.max(anterior, precio) * availableQuantity;
    subtotal += precio * availableQuantity;
  }
  return { base, subtotal, ahorro: base - subtotal };
}

/**
 * Devuelve la etiqueta visual de disponibilidad según el campo stock almacenado en Dolibarr.
 */
export function obtenerIndicadorExistencias(existencias) {
  const unidades = Number(existencias) || 0;

  if (unidades <= 0) {
    return {
      label: 'Sin existencias por el momento',
      variant: 'agotado',
    };
  }

  if (unidades <= 8) {
    return {
      label: `Últimas ${unidades} uds.`,
      variant: 'bajas',
    };
  }

  return {
    label: `Disponible (${unidades} unidades)`,
    variant: 'disponible',
  };
}

