CREATE TABLE IF NOT EXISTS corebyte_productos_guardados (
  usuario_id INT UNSIGNED NOT NULL,
  contenido JSON NOT NULL,
  PRIMARY KEY (usuario_id),
  CONSTRAINT corebyte_productos_guardados_usuario_fk
    FOREIGN KEY (usuario_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
