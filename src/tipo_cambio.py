import requests

def tipo_cambio (codigo, fecha_inicio, fecha_fin):
    r = requests.get(
        "https://estadisticas.bcrp.gob.pe/estadisticas/series/api/" +
            codigo +
            "/json/" +
            fecha_inicio +
            "/" +
            fecha_fin,
        timeout=5)

    r.raise_for_status()
    try:
        datos = r.json()["periods"]
    except ValueError as e:
        raise ValueError(f"No se encontró una serie para los datos solicitados: {r}") from e
    return datos

def to_tabla (datos, moneda):
    tabla = []
    for dato in datos:
        partes = dato["name"].split('.')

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

        tabla.append({
                         "fecha": fecha,
                         "moneda": moneda,
                         "soles_por_unidad": tipo_cambio
                     })

    return tabla


def main():
    output = tipo_cambio("PD04640PD", "2024-12-02", "2024-12-04")
    print(output)
    print(to_tabla(output, "USD"))
    

if __name__ == "__main__":
    main()


