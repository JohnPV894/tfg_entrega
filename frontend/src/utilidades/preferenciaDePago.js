export const tarjetasDisponibles = {
  visa: 'Tarjeta Visa',
  mastercard: 'Tarjeta Mastercard',
};

export function limpiarPreferenciaAnterior(usuario) {
  if (!usuario) return;
  try {
    localStorage.removeItem(`bituno:preferencia-de-pago:${usuario.id}`);
    localStorage.removeItem(`corebyte:tarjeta-de-prueba:${usuario.id}`);
  } catch {
    // El navegador puede bloquear el almacenamiento local.
  }
}
