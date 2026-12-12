ALTER TABLE corebyte_pedidos
  ADD COLUMN factura_proximo_intento DATETIME NULL,
  ADD COLUMN factura_intentos INT UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN factura_enviada_en DATETIME NULL,
  ADD INDEX idx_factura_pendiente (factura_proximo_intento);
