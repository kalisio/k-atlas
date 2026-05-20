#!/usr/bin/env bash
set -euo pipefail

URL="https://services.data.shom.fr/INSPIRE/telechargement/prepackageGroup/DELMAR-PACK_DL/prepackage/DELMAR/file/DELMAR.7z"
ARCHIVE="DELMAR.7z"
ROOT_DIR="DELMAR"
OUT_NAME="delmar"
TMP_GEOJSON="./$OUT_NAME.geojson"

curl -L -o "$ARCHIVE" "$URL"
7z x "$ARCHIVE"

SHP_LIST=(
  "$ROOT_DIR/1_Lignes_base_droites/SHAPE/Lignes_base_droites_WGS84.shp"
  "$ROOT_DIR/2_Lim_ext_mer_territoriale/SHAPE/Lim_ext_MT_WGS84.shp"
  "$ROOT_DIR/3_Lim_ext_zone_contigue/SHAPE/Lim_ext_ZC_WGS84.shp"
  "$ROOT_DIR/4_Lim_ext_zone_economique_exclusive/SHAPE/Lim_ext_ZEE_WGS84.shp"
  "$ROOT_DIR/5_Delim_avec_accord/SHAPE/Delim_accord_WGS84.shp"
  "$ROOT_DIR/6_Lim_sans_accord/SHAPE/Lim_sans_accord_WGS84.shp"
  "$ROOT_DIR/7_Lim_ext_plateau_continental/SHAPE/Lim_ext_PC_WGS84.shp"
)

for shp in "${SHP_LIST[@]}"; do
  [ -f "$shp" ] || { echo "Fichier introuvable : $shp" >&2; exit 1; }
done

first=1
for shp in "${SHP_LIST[@]}"; do
  if [ "$first" -eq 1 ]; then
    ogr2ogr -f GeoJSON "$TMP_GEOJSON" "$shp" -t_srs EPSG:4326 -nln delmar
    first=0
  else
    ogr2ogr -f GeoJSON -update -append "$TMP_GEOJSON" "$shp" -t_srs EPSG:4326 -nln delmar
  fi
done

tippecanoe \
  -z15 \
  -Z2 \
  -rg \
  --projection=EPSG:4326 \
  --output "./$OUT_NAME.pmtiles" \
  -l delmar \
  -f \
  "$TMP_GEOJSON"

rm -rf "$ARCHIVE" "$ROOT_DIR" "$TMP_GEOJSON"