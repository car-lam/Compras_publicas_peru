# Compras públicas del Perú

Análisis de las contrataciones del Estado peruano con datos abiertos, SQL (DuckDB), Python y Power BI. Los montos en dólares y euros se convierten a soles con el tipo de cambio de la API del BCRP.

## Pregunta

**¿Qué cambió en las compras del Estado con la Ley 32069, vigente desde el 22/04/2025?**

1. ¿Cuántos procesos quedan desiertos, y en qué rubros y regiones?
2. ¿Cuántos días pasan de la convocatoria a la adjudicación?
3. ¿Cuántos proveedores participan?
4. ¿Qué tan concentradas están las adjudicaciones en pocos proveedores?

## Hallazgos

Los principales hallazgos se pueden observar en el siguiente dashboard:

![Dashboard de compras públicas antes y después de la Ley 32069](hallazgos/dashboard.png)

El archivo de Power BI está en [hallazgos/compras_publicas.pbix](hallazgos/compras_publicas.pbix).

Las conclusiones principales son:

- Después de la entrada en vigencia de la ley, el monto típico (mediana) por adjudicación aumentó un 8 % en servicios y bajó un 9.8 % en obras. Se comparan los 12 meses anteriores (22/04/2024 – 21/04/2025) con los 12 posteriores (22/04/2025 – 21/04/2026), según la fecha de convocatoria.
- La cantidad de adjudicaciones cayó un 58 % en mayo de 2025, el primer mes completo después de la ley, en comparación con mayo de 2024 (por mes de convocatoria). También hay una disminución en enero, que se repite cada año.

Aún hace falta ver cómo evolucionan las tendencias en los próximos años.

## Datos

| Tabla | Una fila es… |
|---|---|
| `main` | un proceso de contratación |
| `tender_items` | un ítem convocado |
| `tender_tenderers` | un proveedor en un proceso |
| `awards` | una adjudicación |
| `awards_suppliers` | el ganador de una adjudicación |
| `contracts` | un contrato |
| `parties` | una organización y su rol en un proceso |

- **Contrataciones:** OECE, Portal de Contrataciones Abiertas, vía [OCP Data Registry](https://data.open-contracting.org/en/publication/135). Formato OCDS, copia del 04/10/2026, archivos de 2024, 2025 y 2026. Licencia [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Los datos se filtraron y los montos se convirtieron a soles.
- **Tipo de cambio:** Banco Central de Reserva del Perú, [BCRPData](https://estadisticas.bcrp.gob.pe/estadisticas/series/), series diarias `PD04640PD` (soles por dólar) y `PD04699XD` (dólares por euro).

Los datos originales no están en el repositorio: son pesados y `parties` incluye correos y teléfonos. El `.pbix` contiene datos por adjudicación (proceso, fecha, departamento, categoría, moneda y monto), sin nombres, RUC ni contactos.

## Cómo reproducirlo

Requiere [uv](https://docs.astral.sh/uv/) y el [cliente de DuckDB](https://duckdb.org/docs/installation/).

```bash
uv sync
./descargar.sh 2024 2025 2026   # ~560 MB de descarga, 2.4 GB en disco
uv run src/tipo_cambio.py       # tipo de cambio del BCRP → datos/limpios/tipo_cambio.csv
duckdb < sql/05_tabla_dashboards.sql   # tabla del dashboard → datos/limpios/dashboard.csv
```

Las demás consultas de `sql/` se ejecutan igual, por ejemplo `duckdb < sql/01_exploracion.sql`.

`descargar.sh` descarga la versión vigente en la fuente, por lo que las cifras pueden variar respecto a la copia usada aquí.

## Estructura

- `descargar.sh`: descarga los datos originales en `datos/crudos/`
- `src/tipo_cambio.py`: consulta la API del BCRP y guarda el tipo de cambio
- `sql/`: exploración, análisis, validación del tipo de cambio y tabla del dashboard
- `hallazgos/`: dashboard y notas por semana

## Limitaciones

- El año del archivo no es el de la convocatoria: hay que filtrar por `tender_datePublished`.
- Los procesos recientes pueden estar incompletos, porque aún no se adjudican.
- `tender_tenderers` podría contener participantes registrados y no ofertas presentadas; está por confirmar.
- Los montos en monedas distintas de PEN, USD y EUR no se convirtieron y no se incluyen en los montos.
- Un monto de 0 no significa que la compra sea gratuita.
- Comparar antes y después de la ley no prueba que la ley causó el cambio.
- Un indicador atípico es una pregunta, no una acusación.
