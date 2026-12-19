# Compras públicas del Perú

Análisis de las contrataciones del Estado peruano con datos abiertos, SQL (DuckDB) y Python.

> En construcción: por ahora está la exploración inicial en SQL.

## Pregunta

**¿Qué cambió en las compras del Estado con la Ley 32069, vigente desde el 22/04/2025?**

1. ¿Cuántos procesos quedan desiertos, y en qué rubros y regiones?
2. ¿Cuántos días pasan de la convocatoria a la adjudicación?
3. ¿Cuántos proveedores participan?
4. ¿Qué tan concentradas están las adjudicaciones en pocos proveedores?

## Hallazgos

Los hallazgos se irán colocando en la carpeta [hallazgos](hallazgos/).

## Datos

Fuente: OECE, Portal de Contrataciones Abiertas, vía [OCP Data Registry](https://data.open-contracting.org/en/publication/135), en formato OCDS. Licencia [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Se usa la copia del 04/10/2026, archivos de 2024, 2025 y 2026.

| Tabla | Una fila es… |
|---|---|
| `main` | un proceso de contratación |
| `tender_items` | un ítem convocado |
| `tender_tenderers` | un proveedor en un proceso |
| `awards` | una adjudicación |
| `awards_suppliers` | el ganador de una adjudicación |
| `contracts` | un contrato |
| `parties` | una organización y su rol en un proceso |

Los datos originales no están en el repositorio: son pesados y `parties` incluye correos y teléfonos. Aquí solo se publican resultados agregados.

## Cómo reproducirlo

Requiere [uv](https://docs.astral.sh/uv/) y el [cliente de DuckDB](https://duckdb.org/docs/installation/).

```bash
uv sync
./descargar.sh 2024 2025 2026   # ~560 MB de descarga, 2.4 GB en disco
duckdb < sql/01_exploracion.sql
```

El script descarga la versión vigente en la fuente, por lo que las cifras pueden variar respecto a la copia usada aquí.

## Estructura

- `descargar.sh`: descarga los datos originales en `datos/crudos/`
- `sql/`: consultas de exploración y análisis
- `datos/publicos/`: datos agregados que sí se publican

## Limitaciones

- El año del archivo no es el de la convocatoria: hay que filtrar por `tender_datePublished`.
- Los procesos recientes pueden estar incompletos, porque aún no se adjudican.
- `tender_tenderers` podría contener participantes registrados y no ofertas presentadas; está por confirmar.
- Un monto de 0 no significa que la compra sea gratuita.
- Comparar antes y después de la ley no prueba que la ley causó el cambio.
- Un indicador atípico es una pregunta, no una acusación.
