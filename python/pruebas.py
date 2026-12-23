import requests

r = requests.get(
    "https://estadisticas.bcrp.gob.pe/estadisticas/series/api/PD04640PD/json/2025-01-01/2025-01-07",
    timeout=5)
r.raise_for_status()
datos = r.json()
print(r.status_code)
print(r.headers["Content-Type"])

for valor in datos["periods"]:
    print(valor["name"], valor["values"][0])
