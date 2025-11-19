#!/usr/bin/env bash
set -e

SCAD="Papierkorb2.scad"          # ggf. anpassen
OUTDIR="stl-papierkorb2"

mkdir -p "${OUTDIR}"

render_flat () {
    local id="$1"
    local outfile="$2"

    echo "Erzeuge ${outfile} (export_id=${id}) ..."
    openscad \
        -o "${OUTDIR}/${outfile}" \
        -D 'export_mode="flat"' \
        -D "export_id=\"${id}\"" \
        "${SCAD}"
}

render_assembled () {
    local outfile="$1"
    echo "Erzeuge ${outfile} (komplett zusammengesetzt) ..."
    openscad \
        -o "${OUTDIR}/${outfile}" \
        -D 'export_mode="assembled"' \
        "${SCAD}"
}

# ---------------------------------------------------------
# 1) Pärchen
# ---------------------------------------------------------
render_flat "pair_5x7" "papierkorb_pair_5x7.stl"
render_flat "pair_5x8" "papierkorb_pair_5x8.stl"
render_flat "pair_5x9" "papierkorb_pair_5x9.stl"

# ---------------------------------------------------------
# 2) Einzelteile – Beispiele
#    (Liste nach Bedarf erweitern/ändern)
# ---------------------------------------------------------
render_flat "floor_0_0"      "papierkorb_floor_0_0.stl"
render_flat "floor_1_0"      "papierkorb_floor_1_0.stl"

render_flat "wall_posY_0_0"  "papierkorb_wall_posY_0_0.stl"
render_flat "wall_posY_0_1"  "papierkorb_wall_posY_0_1.stl"
render_flat "wall_posY_0_2"  "papierkorb_wall_posY_0_2.stl"
render_flat "wall_posY_1_0"  "papierkorb_wall_posY_1_0.stl"
render_flat "wall_posY_1_1"  "papierkorb_wall_posY_1_1.stl"
render_flat "wall_posY_1_2"  "papierkorb_wall_posY_1_2.stl"

render_flat "wall_posX_0_0"  "papierkorb_wall_posX_0_0.stl"
render_flat "wall_posX_0_1"  "papierkorb_wall_posX_0_1.stl"
render_flat "wall_posX_0_2"  "papierkorb_wall_posX_0_2.stl"

# ---------------------------------------------------------
# 3) Optional: Komplett montierten Korb als eine STL
# ---------------------------------------------------------
render_assembled "papierkorb_assembled.stl"

echo "Fertig. STLs liegen in: ${OUTDIR}"
