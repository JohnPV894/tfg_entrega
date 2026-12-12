import { ChevronDown, Cpu, Database, ExternalLink, MemoryStick, Monitor } from 'lucide-react';

const iconos = {
  Procesador: Cpu,
  Gráfica: Monitor,
  'Memoria RAM': MemoryStick,
  Almacenamiento: Database,
  Pantalla: Monitor,
};

function descripcionLegible(descripcion) {
  if (!/<[a-z][^>]*>/i.test(descripcion)) return descripcion;
  const plantilla = document.createElement('template');
  plantilla.innerHTML = descripcion;
  plantilla.content.querySelectorAll('script, style').forEach(elemento => elemento.remove());
  plantilla.content.querySelectorAll('p, div, li, br').forEach(elemento => elemento.after('\n'));
  return plantilla.content.textContent.trim();
}

export function ResumenComputadora({ ficha }) {
  return (
    <>
      {ficha.resumen && <p className="ficha-equipo__resumen">{ficha.resumen}</p>}
      {ficha.destacados.length > 0 && (
        <dl className="ficha-equipo__destacados">
          {ficha.destacados.map(({ etiqueta, valor }, indice) => {
            const Icono = iconos[etiqueta] ?? Cpu;
            return (
              <div key={indice}>
                <Icono size={19} aria-hidden="true" />
                <dt>{etiqueta}</dt>
                <dd>{valor}</dd>
              </div>
            );
          })}
        </dl>
      )}
      {ficha.grupos.length > 0 && (
        <a className="ficha-equipo__enlace" href="#especificaciones-equipo">
          Ver especificaciones <ChevronDown size={16} aria-hidden="true" />
        </a>
      )}
    </>
  );
}

export default function FichaComputadora({ ficha, descripcion }) {
  return (
    <div className="ficha-equipo">
      {(descripcion || ficha.nota) && (
        <section className="ficha-equipo__panel" aria-labelledby="sobre-equipo">
          <h2 id="sobre-equipo">Sobre el producto</h2>
          {descripcion && <p className="ficha-equipo__descripcion">{descripcionLegible(descripcion)}</p>}
          {ficha.nota && <p className="ficha-equipo__nota">{ficha.nota}</p>}
        </section>
      )}
      {ficha.grupos.length > 0 && (
        <section className="ficha-equipo__panel" aria-labelledby="especificaciones-equipo">
          <h2 id="especificaciones-equipo" tabIndex={-1}>Especificaciones técnicas</h2>
          <div className="ficha-equipo__grupos">
            {ficha.grupos.map(({ titulo, filas }, indice) => (
              <details key={indice} open={indice < 2}>
                <summary>{titulo}<ChevronDown size={17} aria-hidden="true" /></summary>
                <dl>
                  {filas.map(({ etiqueta, valor }, posicion) => (
                    <div key={posicion}>
                      <dt>{etiqueta}</dt><dd>{valor}</dd>
                    </div>
                  ))}
                </dl>
              </details>
            ))}
          </div>
          {ficha.fuente && (
            <a className="ficha-equipo__enlace" href={ficha.fuente}>
              Especificaciones del fabricante <ExternalLink size={15} aria-hidden="true" />
            </a>
          )}
        </section>
      )}
    </div>
  );
}
