#!/usr/bin/env python3
"""Porovná dvě jazykové varianty modelu: kód musí být stejný, lišit se smějí
jen komentáře a texty v uvozovkách.

Používá se v CI (viz .github/workflows/render.yml), ale hodí se i ručně:

    python3 tools/check-lang.py rugged-box-v2.scad rugged-box-v2-en.scad

Návratový kód 0 = kód je shodný, 1 = rozešel se (vypíše první rozdíly).

Proč zvlášť komentáře a řetězce: česká a anglická varianta mají jiné
komentáře (jiný jazyk) a jiné chybové hlášky v assert(), ale geometrie musí
zůstat identická. Kdyby se rozešel i kód, začnou se oba soubory tiše
rozcházet a nikdo si toho nevšimne.
"""

import re
import sys


def strip_code(text):
    """Odstraní komentáře a obsah řetězců, zbytek srovná na bílé znaky.

    Bere v ohledu i escaped uvozovky uvnitř řetězců a víceřádkové /* */
    komentáře. Po odstranění se posloupnosti bílých znaků srovnají na jednu
    mezeru, aby rozdíly ve formátování nebyly falešný poplach.
    """
    out = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        nxt = text[i + 1] if i + 1 < n else ""

        if c == "/" and nxt == "/":                    # řádkový komentář
            while i < n and text[i] != "\n":
                i += 1
        elif c == "/" and nxt == "*":                  # blokový komentář
            i += 2
            while i < n - 1 and not (text[i] == "*" and text[i + 1] == "/"):
                i += 1
            i += 2
        elif c == '"':                                 # řetězec
            i += 1
            while i < n:
                if text[i] == "\\":
                    i += 2
                    continue
                if text[i] == '"':
                    i += 1
                    break
                i += 1
            out.append('""')                           # místo obsahu značka
        else:
            out.append(c)
            i += 1

    code = "".join(out)
    code = re.sub(r"\s+", " ", code)                   # srovnat bílé znaky
    return [ln.strip() for ln in code.split(";") if ln.strip()]


def main():
    if len(sys.argv) != 3:
        print(__doc__.strip().splitlines()[3], file=sys.stderr)
        return 2

    a = strip_code(open(sys.argv[1], encoding="utf-8").read())
    b = strip_code(open(sys.argv[2], encoding="utf-8").read())

    if a == b:
        print(f"kód je shodný ({len(a)} příkazů v obou souborech)")
        return 0

    print("CHYBA: kód se rozešel -- lišit se smějí jen komentáře "
          "a texty v uvozovkách", file=sys.stderr)
    shown = 0
    for i in range(max(len(a), len(b))):
        x = a[i] if i < len(a) else "<chybí>"
        y = b[i] if i < len(b) else "<chybí>"
        if x != y:
            print(f"  příkaz {i + 1}:", file=sys.stderr)
            print(f"    {sys.argv[1]}: {x[:160]}", file=sys.stderr)
            print(f"    {sys.argv[2]}: {y[:160]}", file=sys.stderr)
            shown += 1
            if shown >= 5:
                print("  (další rozdíly vynechány)", file=sys.stderr)
                break
    return 1


if __name__ == "__main__":
    sys.exit(main())
