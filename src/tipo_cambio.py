import requests
import json
from pathlib import Path
from time import sleep
import csv

RAIZ = Path(__file__).resolve().parent.parent


def tipo_cambio(codigo, fecha_inicio, fecha_fin):
    for i in range(5):
        print("Intento " + str(i))
        try:
            r = requests.get(
                "https://estadisticas.bcrp.gob.pe/estadisticas/series/api/"
                + codigo
                + "/json/"
                + fecha_inicio
                + "/"
                + fecha_fin,
                timeout=5,
            )

            r.raise_for_status()

            break

        except (requests.ConnectionError, requests.Timeout):
            if i == 4:
                raise requests.ConnectionError("No se pudo establecer la conexión")
            else:
                print("Esperar " + str(2**i) + "s")
                sleep(2**i)
                continue

    try:
        datos = r.json()["periods"]
    except ValueError as e:
        raise ValueError(
            f"No se encontró una serie para los datos solicitados: {r}"
        ) from e
    return datos


def to_tabla(datos, moneda):
    tabla = []
    for dato in datos:
        partes = dato["name"].split(".")

        anio = "20" + partes[2]

        match partes[1]:
            case "Ene":
                mes = "01"
            case "Feb":
                mes = "02"
            case "Mar":
                mes = "03"
            case "Abr":
                mes = "04"
            case "May":
                mes = "05"
            case "Jun":
                mes = "06"
            case "Jul":
                mes = "07"
            case "Ago":
                mes = "08"
            case "Set":
                mes = "09"
            case "Oct":
                mes = "10"
            case "Nov":
                mes = "11"
            case "Dic":
                mes = "12"
            case _:
                raise ValueError(f"Mes desconocido: {partes[1]}")

        dia = partes[0]

        fecha = anio + "-" + mes + "-" + dia

        if dato["values"][0] == "n.d.":
            continue
        else:
            tipo_cambio = float(dato["values"][0])

        tabla.append({"fecha": fecha, "moneda": moneda, "valor": tipo_cambio})

    return tabla


def obtener(codigo, inicio, fin, moneda):
    carpeta = RAIZ / "datos" / "api"
    carpeta.mkdir(parents=True, exist_ok=True)

    archivo = carpeta / f"{codigo}_{inicio}_{fin}"

    if archivo.exists():
        return json.loads(archivo.read_text(encoding="utf-8"))
    else:
        datos = to_tabla(tipo_cambio(codigo, inicio, fin), moneda)
        archivo.write_text(json.dumps(datos), encoding="utf-8")
        return datos


def to_soles(pen_usd, usd_eur):
    tabla = []
    dolar = {}

    for fila in pen_usd:
        dolar[fila["fecha"]] = fila["valor"]
        tabla.append({
                         "fecha": fila["fecha"],
                         "moneda": "USD",
                         "soles_por_unidad": fila["valor"]
                     })

    for fila in usd_eur:
        if fila["fecha"] in dolar:
            tabla.append(
                {
                    "fecha": fila["fecha"],
                    "moneda": "EUR",
                    "soles_por_unidad": fila["valor"] * dolar[fila["fecha"]],
                }
            )
    return tabla

def write_to_csv(datos):
    carpeta = Path(RAIZ) / "datos" / "limpios"
    carpeta.mkdir(parents=True, exist_ok=True)

    archivo = carpeta / "tipo_cambio.csv"

    with archivo.open("w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=["fecha", "moneda", "soles_por_unidad"])
        w.writeheader()
        w.writerows(datos)

def main():
    pen_usd = obtener("PD04640PD", "2023-12-26", "2026-09-30", "PEN/USD")
    usd_eur = obtener("PD04699XD", "2023-12-26", "2026-09-30", "USD/EUR")

    tabla = to_soles(pen_usd, usd_eur)
    write_to_csv(tabla)
    
    print(tabla[-1])


if __name__ == "__main__":
    main()
