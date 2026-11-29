#!/usr/bin/env bash
# Zrcadlí projekt do jiné složky -- záloha, gdrive, USB, cokoli.
#
#   tools/sync.sh                        # výchozí cíl (gdrive na tomto stroji)
#   tools/sync.sh /cesta/do/slozky       # jiný cíl
#   tools/sync.sh --force [cíl]          # přepsat i soubory změněné v cíli
#
# Jednosměrně: odsud -> cíl. Kopíruje se všechno kromě .git/ (historie)
# a dist/ (mezivýstupy), navíc hotové STL a DXF z dist/, pokud existují.
# V cíli se nic nemaže -- soubory, které v projektu nejsou (třeba starší
# verze modelu), tam zůstanou.
#
# Pojistka proti přepsání cizí práce: před kopírováním se každý sledovaný
# soubor, který v cíli existuje, porovná md5 s projektem a s posledním
# commitem (HEAD). Když se liší od obojího, někdo ho v cíli upravil a
# skript se zeptá, než ho přepíše. Když není terminál pro dotaz (skript,
# CI), spadne a je potřeba --force.
#
# Na konci porovná md5 modelu v obou kopiích. Načasování se nedá použít:
# na rclone mountu (gdrive) se časy souborů nezachovávají spolehlivě.

set -euo pipefail
cd "$(dirname "$0")/.."

FORCE=""
DEST=""
for arg in "$@"; do
    case "$arg" in
        -f|--force) FORCE=1 ;;
        -*)         echo "neznámý přepínač: $arg" >&2; exit 2 ;;
        *)          DEST="$arg" ;;
    esac
done
DEST="${DEST:-/mnt/gdrive/3D/_OpenSCAD/_OK1HRA_parameterizable_rugged_box}"
MODEL="rugged-box-v2.scad"

command -v rsync >/dev/null 2>&1 || {
    echo "chybí rsync (sudo apt install rsync)" >&2
    exit 1
}
[ -d "$DEST" ] || {
    echo "cíl neexistuje: $DEST" >&2
    exit 1
}

md5_of() { md5sum "$1" | cut -d' ' -f1; }

# md5 souboru v posledním commitu; prázdné, když tu není git
head_md5() {
    git show "HEAD:$1" 2>/dev/null | md5sum | cut -d' ' -f1
}

# --- pojistka: soubory, které v cíli někdo upravil -------------------------
changed=()
while IFS= read -r f; do
    [ -f "$DEST/$f" ] || continue
    a=$(md5_of "$f")
    b=$(md5_of "$DEST/$f")
    [ "$a" = "$b" ] && continue          # stejné, není co řešit
    h=$(head_md5 "$f")
    [ -n "$h" ] && [ "$b" = "$h" ] && continue   # jen starší synchronizace
    changed+=("$f")
done < <(git ls-files 2>/dev/null || find . -path ./.git -prune -o \
         -path ./dist -prune -o -type f -print | sed 's|^\./||')

if [ ${#changed[@]} -gt 0 ]; then
    echo "V cíli se liší od projektu i od posledního commitu:"
    printf '  %s\n' "${changed[@]}"
    if [ -n "$FORCE" ]; then
        echo "  --force: přepisuji"
    elif [ ! -t 0 ]; then
        echo "CHYBA: není terminál pro dotaz, spusť znovu s --force" >&2
        exit 1
    else
        read -r -p "Přepsat je? [a/N] " answer
        case "$answer" in
            [aA]*) ;;
            *) echo "zrušeno, v cíli zůstalo vše při starém"; exit 1 ;;
        esac
    fi
fi

# --- kopírování ------------------------------------------------------------
rsync -a --exclude='.git/' --exclude='dist/' ./ "$DEST/"

# hotové výstupy z dist/ (STL, DXF) -- jen když existují
shopt -s nullglob
outputs=(dist/*.stl dist/*.dxf)
if [ ${#outputs[@]} -gt 0 ]; then
    cp -uf "${outputs[@]}" "$DEST/"
fi
shopt -u nullglob

# --- kontrola, že model v cíli opravdu sedí --------------------------------
src=$(md5_of "$MODEL")
dst=$(md5_of "$DEST/$MODEL")
if [ "$src" != "$dst" ]; then
    echo "CHYBA: $MODEL v cíli nesouhlasí" >&2
    echo "  zdroj: $src" >&2
    echo "  cíl:   $dst" >&2
    exit 1
fi

echo "zsynchronizováno: $DEST"
echo "  $MODEL  md5 $src  (shodné)"
