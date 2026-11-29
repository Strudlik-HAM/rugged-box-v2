#!/usr/bin/env bash
# Vyrenderuje všechny výstupy pro Release do dist/.
#
#   tools/export.sh                            # přes docker (stejně jako CI)
#   OPENSCAD=/cesta/k/openscad tools/export.sh # místní binárka
#
# Co vznikne:
#   dist/rugged-box-v2-print.stl        všech 6 dílů rozložených na podložku
#   dist/rugged-box-v2-<díl>.stl        jednotlivé díly (base, lid, clip,
#                                       pocket, trowel), každý zvlášť
#   dist/rugged-box-v2-gasket.stl       volitelné TPU těsnění do drážky
#   dist/rugged-box-v2-insert.stl       volitelná TPU vložka do přihrádky
#   dist/rugged-box-v2-panel-base.dxf   obrys panelu pro laser
#
# DXF se navíc kopíruje do exports/, odkud je v gitu: je malý a textový,
# takže se dá číst v diffu. Když se model změní, spusť tenhle skript a
# commitni i nový exports/ -- hlídá to CI.

set -euo pipefail
cd "$(dirname "$0")/.."

MODEL="rugged-box-v2.scad"
DIST="dist"
IMAGE="${IMAGE:-openscad/openscad:dev}"

mkdir -p "$DIST" exports

openscad_run() {
    if [ -n "${OPENSCAD:-}" ]; then
        "$OPENSCAD" "$@"
    else
        # --user a HOME: bez toho patří výstupy rootovi a fontconfig si
        # stěžuje na nezapisovatelnou cache
        docker run --rm --user "$(id -u):$(id -g)" \
            -e HOME=/tmp -e XDG_CACHE_HOME=/tmp/.cache \
            -v "$PWD":/work -w /work "$IMAGE" openscad "$@"
    fi
}

render() {
    local out="$1"
    shift
    echo "--- $out"
    openscad_run -o "$out" "$@" "$MODEL"
}

render "$DIST/rugged-box-v2-print.stl" -D 'mode="print"'

for part in base lid clip pocket trowel; do
    render "$DIST/rugged-box-v2-$part.stl" \
        -D 'mode="part"' -D "part_name=\"$part\""
done

# volitelné TPU díly se zapínají parametrem; do releasu patří taky
render "$DIST/rugged-box-v2-gasket.stl" \
    -D 'mode="part"' -D 'part_name="gasket"' -D 'have_gasket=true'
render "$DIST/rugged-box-v2-insert.stl" \
    -D 'mode="part"' -D 'part_name="insert"' -D 'have_insert=true'

render "$DIST/rugged-box-v2-panel-base.dxf" \
    -D 'mode="dxf"' -D 'have_panel_base=true'
cp "$DIST/rugged-box-v2-panel-base.dxf" exports/

echo
echo "Kontrola výstupů:"
for stl in "$DIST"/*.stl; do
    python3 tools/stlcheck.py "$stl" |
        grep -E "soubor|trojúhel|dílů|vodotěsný" | tr '\n' ' '
    echo
done
