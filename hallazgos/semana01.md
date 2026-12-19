# Hallazgos semana 1

Salvo que se indique otra cosa, las cifras son de procesos **convocados desde 2024** (217 072) y los
montos son **convocados**, no gastados.

1. **Estos archivos no sirven para estudiar años anteriores a 2024.** Aunque son los archivos de 2024,
2025 y 2026, traen procesos convocados desde 2013, pero de forma despareja: 110 de 2018 frente a
80 111 de 2024. No es una caída real de las convocatorias, sino un efecto de qué archivos se descargaron.

2. **La Adjudicación Simplificada es el procedimiento más usado**, con 61 824 procesos (28 %). Es casi
el doble que el segundo, la Licitación Pública Abreviada, con 32 328 (15 %).

3. **Las obras son pocas, pero concentran la mayor parte del monto.** Son el 13 % de los procesos y
cerca del 60 % del monto convocado (unos S/ 201 mil millones). La obra mediana se convoca por
S/ 1.28 millones, unas 10 veces la compra mediana de bienes (S/ 126 mil).

4. **Todas las Adjudicaciones Selectivas son de Petroperú**, y el 26 % (302 de 1174) tiene monto 0.
Queda pendiente averiguar qué significa ese 0: no implica que la compra sea gratuita.

5. **Convocar más no es lo mismo que convocar por más monto.** Por cantidad lideran el Seguro Social de
Salud (4376), el OEFA (3614) y el Gobierno Regional de Puno (2881). Por monto, Provías Nacional
(S/ 18.0 mil millones, con solo 773 procesos), el Seguro Social de Salud (S/ 11.6 mil millones) y el
Programa Nacional de Inversiones en Salud (S/ 9.8 mil millones). Queda pendiente revisar las obras
que se convocan más de una vez, porque su monto se suma repetido.

## Nota sobre los montos

La columna `tender_value_amount_PEN` a veces vale 0 aunque el monto original sea mayor que 0. Por eso,
en los hallazgos 3 y 5 se usa `tender_value_amount` si la moneda es PEN y `tender_value_amount_PEN` en
las demás. Quedan 667 procesos en otras monedas sin convertir, que cuentan como 0.
