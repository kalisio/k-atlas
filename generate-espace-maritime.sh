#!/usr/bin/env bash
set -euo pipefail

URL="https://services.data.shom.fr/INSPIRE/telechargement/prepackageGroup/ESPACES_MARITIMES_PACK_DL/prepackage/ESPACES_MARITIMES/file/ESPACES_MARITIMES.7z"
ARCHIVE="ESPACES_MARITIMES.7z"
ROOT_DIR="ESPACES_MARITIMES"
OUT_NAME="espaces_maritimes"
TMP_GEOJSON="./$OUT_NAME.geojson"

curl -L -o "$ARCHIVE" "$URL"
7z x "$ARCHIVE"

SHP_LIST=(
  "$ROOT_DIR/1_mer_territoriale/SHAPE/EspMar_FR_MT_WGS84.shp"
  "$ROOT_DIR/2_zone_contigue/SHAPE/EspMar_FR_ZC_WGS84.shp"
  "$ROOT_DIR/3_zone_economique_exclusive/SHAPE/EspMar_FR_ZEE_WGS84.shp"
  "$ROOT_DIR/4_plateau_continental/SHAPE/EspMar_FR_PC_WGS84.shp"
)

for shp in "${SHP_LIST[@]}"; do
  [ -f "$shp" ] || { echo "Fichier introuvable: $shp" >&2; exit 1; }
done

first=1
for shp in "${SHP_LIST[@]}"; do
  if [ "$first" -eq 1 ]; then
    ogr2ogr -f GeoJSON "$TMP_GEOJSON" "$shp" -t_srs EPSG:4326 -nln espaces_maritimes
    first=0
  else
    ogr2ogr -f GeoJSON -update -append "$TMP_GEOJSON" "$shp" -t_srs EPSG:4326 -nln espaces_maritimes
  fi
done

tippecanoe \
  -o "./$OUT_NAME.mbtiles" \
  -l espaces_maritimes \
  --force \
  --read-parallel \
  --maximum-zoom=12 \
  "$TMP_GEOJSON"

  rm -rf "$ARCHIVE" "$ROOT_DIR" "$TMP_GEOJSON"