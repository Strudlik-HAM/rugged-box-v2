#!/usr/bin/env bash
# Nařeže STL pro Prusa MINI+ a volitelně odešle tisk do tiskárny.
#
#   tools/print.sh --status                       # jen stav tiskárny
#   tools/print.sh dist/rugged-box-v2-clip.stl    # nařeže a nabídne odeslání
#   tools/print.sh --no-upload ...stl             # jen nařeže
#   tools/print.sh --dry-run ...stl               # jen vypíše, co by udělal
#   tools/print.sh --nozzle 0.4 ...stl            # jiná tryska (výchozí dle configu)
#
# Nastavení je v tools/print.conf (vzor: tools/print.conf.example). Ten
# soubor není v gitu -- obsahuje heslo k PrusaLinku (API klíč z displeje:
# Settings -> Network -> PrusaLink).
#
# Dvě věci, které tenhle skript obchází a které je dobré znát:
#  1. Flatpak PrusaSlicer spouští aplikaci na pozadí, takže příkaz se vrátí
#     dřív, než je G-code hotový. Skript proto na výstup čeká.
#  2. MINI+ profily ukládají binární G-code (.bgcode) s názvem podle šablony,
#     takže se výsledný soubor hledá, neodhaduje.

set -euo pipefail
cd "$(dirname "$0")/.."

CONF="tools/print.conf"
DRY=""
UPLOAD=1
STATUS_ONLY=""
YES=""
NOZZLE=""
STL=""

while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run)   DRY=1 ;;
        --no-upload) UPLOAD="" ;;
        --status)    STATUS_ONLY=1 ;;
        --yes|-y)    YES=1 ;;
        --nozzle)    NOZZLE="${2:-}"; shift ;;
        -h|--help)   sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        -*)          echo "neznámý přepínač: $1" >&2; exit 2 ;;
        *)           STL="$1" ;;
    esac
    shift
done

[ -f "$CONF" ] || {
    echo "chybí $CONF -- zkopíruj tools/print.conf.example a doplň heslo" >&2
    exit 1
}
# shellcheck disable=SC1090
. "$CONF"

NOZZLE="${NOZZLE:-${DEFAULT_NOZZLE:-0.6}}"
case "$NOZZLE" in
    0.4) PRINTER_PROFILE="$PRINTER_PROFILE_04"; PRINT_PROFILE="$PRINT_PROFILE_04" ;;
    0.6) PRINTER_PROFILE="$PRINTER_PROFILE_06"; PRINT_PROFILE="$PRINT_PROFILE_06" ;;
    *)   echo "podporované trysky: 0.4 a 0.6" >&2; exit 2 ;;
esac

SLICER=(flatpak run com.prusa3d.PrusaSlicer)
API="http://${PRINTER_IP}/api/v1"

plink() {   # plink <metoda> <cesta> [curl argumenty...]
    local method="$1" path="$2"
    shift 2
    curl -s --digest -u "${PRINTER_USER}:${PRINTER_PASS}" \
         -X "$method" "$@" "${API}${path}"
}

# --- stav tiskárny ---------------------------------------------------------
if [ -n "$STATUS_ONLY" ]; then
    if [ -z "${PRINTER_PASS:-}" ]; then
        echo "v $CONF chybí PRINTER_PASS (API klíč z displeje tiskárny)" >&2
        exit 1
    fi
    plink GET /status | python3 -c '
import json, sys
d = json.load(sys.stdin)
p = d.get("printer", {})
j = d.get("job", {}) or {}
print("stav:      %s" % p.get("state", "?"))
if j:
    info = j.get("file", {}) or {}
    print("tiskne:    %s" % info.get("display_name", info.get("name", "?")))
    print("hotovo:    %.1f %%" % (j.get("progress", 0)))
    left = j.get("time_remaining")
    if left is not None:
        print("zbývá:     %d min" % (left // 60))
print("tryska:    %s °C / %s °C" % ((p.get("temp_nozzle"), p.get("target_nozzle"))))
print("podložka:  %s °C / %s °C" % ((p.get("temp_bed"), p.get("target_bed"))))
' 2>/dev/null || echo "nepodařilo se přečíst stav (špatný klíč?)" 
    exit 0
fi

[ -n "$STL" ] || { echo "chybí STL: tools/print.sh [přepínače] soubor.stl" >&2; exit 2; }
[ -f "$STL" ] || { echo "soubor neexistuje: $STL" >&2; exit 1; }

# --- 1. slicing ------------------------------------------------------------
echo "tryska ${NOZZLE} mm, profil: ${PRINT_PROFILE}"
echo "řežu $STL ..."
start=$(date +%s)
if [ -n "$DRY" ]; then
    echo "  ${SLICER[*]} --printer-profile \"$PRINTER_PROFILE\" \\"
    echo "      --print-profile \"$PRINT_PROFILE\" \\"
    echo "      --material-profile \"$MATERIAL_PROFILE\" -g \"$STL\""
    echo "  (dry-run: dál se nic nespouští)"
    exit 0
else
    "${SLICER[@]}" --printer-profile "$PRINTER_PROFILE" \
                   --print-profile "$PRINT_PROFILE" \
                   --material-profile "$MATERIAL_PROFILE" \
                   -g "$STL" > /tmp/print-slice.log 2>&1 || true
fi

# Flatpak aplikaci spustí na pozadí, takže se čeká na nový výstupní soubor
# v adresáři se STL. Šablona názvu obsahuje trysku, výšku vrstvy a čas.
outdir=$(dirname "$STL")
base=$(basename "$STL" .stl)
gcode=""
for _ in $(seq 1 180); do
    gcode=$(find "$outdir" -maxdepth 1 -newermt "@$start" \
                 \( -name "${base}*.bgcode" -o -name "${base}*.gcode" \) \
                 -type f 2>/dev/null | head -1)
    [ -n "$gcode" ] && [ -s "$gcode" ] && break
    sleep 1
done
[ -n "$gcode" ] || {
    echo "G-code nevznikl -- podrobnosti:" >&2
    grep -viE "canberra|entrypoint|^---|^$" /tmp/print-slice.log | tail -10 >&2
    exit 1
}
echo "hotovo: $gcode ($(du -h "$gcode" | cut -f1))"

[ "$UPLOAD" = "1" ] || exit 0

# --- 2. odeslání -----------------------------------------------------------
if [ -z "${PRINTER_PASS:-}" ]; then
    echo
    echo "G-code je hotový, ale v $CONF chybí PRINTER_PASS -- neodesílám."
    echo "Klíč najdeš na displeji: Settings -> Network -> PrusaLink."
    exit 0
fi

state=$(plink GET /status | python3 -c 'import json,sys; print(json.load(sys.stdin).get("printer",{}).get("state","?"))' 2>/dev/null || echo "?")
echo "stav tiskárny: $state"
if [ "$state" != "IDLE" ] && [ "$state" != "FINISHED" ]; then
    echo "tiskárna není volná (stav $state) -- neodesílám" >&2
    exit 1
fi

if [ -z "$YES" ]; then
    if [ -t 0 ]; then
        printf "Odeslat a spustit tisk? [a/N] "
        read -r ans
        case "$ans" in [aA]*) ;; *) echo "zrušeno"; exit 0 ;; esac
    else
        echo "spouští se tisk, ale není terminál pro potvrzení -- použij --yes" >&2
        exit 1
    fi
fi

if [ -n "$DRY" ]; then
    echo "  curl --digest -u \"\$PRINTER_USER:\$PRINTER_PASS\" -T \"$gcode\" \\"
    echo "       -H \"Print-After-Upload: ?1\" \"$API/files/local/$(basename "$gcode")\""
    exit 0
fi

echo "nahrávám $(basename "$gcode") a spouštím tisk ..."
plink PUT "/files/local/$(basename "$gcode")" \
      -T "$gcode" -H "Print-After-Upload: ?1" -o /dev/null -w "HTTP %{http_code}\n" || {
    echo "nahrání selhalo" >&2; exit 1; }
echo "odesláno; průběh sleduj přes: tools/print.sh --status"
