#!/bin/bash
set -euo pipefail

URL="https://gisco-services.ec.europa.eu/census/2021/Eurostat_Census-GRID_2021_V2.2.zip"
ZIP_FILE="${ZIP_FILE:-Eurostat_Census-GRID_2021_V2.2.zip}"
EXTRACT_DIR="${EXTRACT_DIR:-Eurostat_Census-GRID_2021_V2.2}"

MBTILES="${1:-population_europe_geostat_2021.mbtiles}"
GPKG="${EXTRACT_DIR}/ESTAT_Census_2021_V2.gpkg"
SOURCE_LAYER="${SOURCE_LAYER:-census2021}"
GEOJSON="${GEOJSON:-carreaux_census_1km.geojson}"

curl -L "$URL" -o "$ZIP_FILE"

unzip -o "$ZIP_FILE"

ogr2ogr \
  -f GeoJSON \
  -s_srs EPSG:3035 \
  -t_srs EPSG:4326 \
  -progress \
  "$GEOJSON" \
  "$GPKG" \
  "$SOURCE_LAYER"

tippecanoe \
  -o "$MBTILES" \
  -Z9 -z11 \
  -L "${SOURCE_LAYER}:${GEOJSON}" \
  --force