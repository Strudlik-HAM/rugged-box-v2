#!/usr/bin/env bash
# Zrcadlí projekt do jiné složky -- záloha, gdrive, USB, cokoli.
#
#   tools/sync.sh                        # výchozí cíl (gdrive na tomto stroji)
#   tools/sync.sh /cesta/do/slozky       # jiný cíl
#
# Jednosměrně: odsud -> cíl. Kopíruje se všechno kromě .git/ (historie)
# a dist/ (mezivýstupy), navíc hotové STL a DXF z dist/, pokud existují.
# V cíli se nic nemaže -- soubory, které v projektu nejsou (třeba starší
# verze modelu), tam zůstanou.
#
# Na konci porovná md5 modelu v obou kopiích. Načasování se nedá použít:
# na rclone mountu (gdrive) se časy souborů nezachovávají spolehlivě.

set -euo pipefail
cd "$(dirname "$0")/.."

DEST="${1:-/mnt/gdrive/3D/_OpenSCAD/_OK1HRA_parameterizable_rugged_box}"
MODEL="rugged-box-v2.scad"

command -v rsync >/dev/null 2>&1 || {
    echo "chybí rsync (sudo apt install rsync)" >&2
    exit 1
}
[ -d "$DEST" ] || {
    echo "cíl neexistuje: $DEST" >&2
    exit 1
}

rsync -a --exclude='.git/' --exclude='dist/' ./ "$DEST/"

# hotové výstupy z dist/ (STL, DXF) -- jen když existují
shopt -s nullglob
outputs=(dist/*.stl dist/*.dxf)
if [ ${#outputs[@]} -gt 0 ]; then
    cp -uf "${outputs[@]}" "$DEST/"
fi
shopt -u nullglob

# kontrola: md5 modelu musí v obou kopiích sedět
src=$(md5sum "$MODEL" | cut -d' ' -f1)
dst=$(md5sum "$DEST/$MODEL" | cut -d' ' -f1)
if [ "$src" != "$dst" ]; then
    echo "CHYBA: $MODEL v cíli nesouhlasí" >&2
    echo "  zdroj: $src" >&2
    echo "  cíl:   $dst" >&2
    exit 1
fi

echo "zsynchronizováno: $DEST"
echo "  $MODEL  md5 $src  (shodné)"
