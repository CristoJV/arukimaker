"""Read geographic boundaries from the GISCO 2024 release."""

import json
from pathlib import Path
from urllib.request import urlopen

from .geometry import equal_earth

CACHE = Path(".cache/gisco")
SOURCE = "https://gisco-services.ec.europa.eu/distribution/v2"


def features(key: str, resource: str):
    path = CACHE / f"{key}.geojson"
    if path.exists():
        return json.loads(path.read_bytes())["features"]

    with urlopen(f"{SOURCE}/{resource}", timeout=60) as response:
        data = response.read()
    collection = json.loads(data)
    CACHE.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return collection["features"]


def project(geometry, meridian):
    parts = geometry["coordinates"]
    if geometry["type"] == "Polygon":
        parts = [parts]
    elif geometry["type"] != "MultiPolygon":
        raise ValueError(f"Unexpected geometry type {geometry['type']}")
    return [[[equal_earth(lon, lat, meridian) for lon, lat in ring]
             for ring in polygon] for polygon in parts]


def regions(country: str, level: int, meridian: float):
    resource = f"nuts/geojson/NUTS_RG_01M_2024_4326_LEVL_{level}.geojson"
    for feature in features(str(level), resource):
        properties = feature["properties"]
        if properties["CNTR_CODE"] == country:
            yield (properties["NUTS_ID"], properties["NAME_LATN"].strip(),
                   project(feature["geometry"], meridian))


def countries(codes: set[str], meridian: float):
    resource = "countries/geojson/CNTR_RG_01M_2024_4326.geojson"
    for feature in features("countries", resource):
        properties = feature["properties"]
        if properties["CNTR_ID"] in codes:
            yield (properties["CNTR_ID"], properties["NAME_ENGL"],
                   project(feature["geometry"], meridian))
