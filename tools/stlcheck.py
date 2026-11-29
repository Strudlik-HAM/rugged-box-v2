#!/usr/bin/env python3
"""Kontrola vyrenderovaného STL: vodotěsnost, počet dílů, rozměry.

Používá se v CI (viz .github/workflows/render.yml), ale hodí se i ručně:

    python3 tools/stlcheck.py muj-dil.stl
    python3 tools/stlcheck.py tisk.stl --components 6
    python3 tools/stlcheck.py viko.stl --facets-gt 7000

Návratový kód je 0 jen když soubor projde všemi požadovanými kontrolami,
takže se dá použít jako podmínka v shellu nebo v CI.

Bez závislostí -- jen standardní knihovna Pythonu 3.
"""

import argparse
import re
import struct
import sys
from collections import defaultdict

# Dva body se považují za totožné, když se shodují na 4 desetinná místa
# (0,1 um). OpenSCAD exportuje souřadnice jako float32, takže hrubší
# zaokrouhlení by slepilo sousední, ale různé vrcholy.
PRECISION = 4


def load_triangles(path):
    """Načte trojúhelníky z ASCII i binárního STL."""
    data = open(path, "rb").read()
    tris = []

    # Binární STL začíná 80bajtovou hlavičkou; ASCII začíná slovem "solid"
    # a má v těle "facet". Některé binární soubory ale také začínají "solid",
    # proto se kontroluje i "facet" v hlavičce.
    if data[:5] == b"solid" and b"facet" in data[:500]:
        text = data.decode("ascii", "ignore")
        nums = re.findall(
            r"vertex\s+([-\d.eE+]+)\s+([-\d.eE+]+)\s+([-\d.eE+]+)", text
        )
        pts = [(float(a), float(b), float(c)) for a, b, c in nums]
        tris = [tuple(pts[i:i + 3]) for i in range(0, len(pts), 3)]
    else:
        count = struct.unpack("<I", data[80:84])[0]
        for k in range(count):
            off = 84 + k * 50          # 50 B = normála + 3 vrcholy + atribut
            v = struct.unpack("<12f", data[off:off + 48])
            tris.append((v[3:6], v[6:9], v[9:12]))
    return tris


def key(point):
    return tuple(round(c, PRECISION) for c in point)


def check_watertight(tris):
    """Vodotěsný manifold = každá orientovaná hrana má právě jeden protějšek.

    Uzavřené těleso má každou hranu použitou dvakrát, jednou v každém směru.
    Když protějšek chybí, je v síti díra; když je ve stejném směru, je
    převrácený trojúhelník.
    """
    edges = defaultdict(int)
    for tri in tris:
        ks = [key(p) for p in tri]
        for i in range(3):
            edges[(ks[i], ks[(i + 1) % 3])] += 1
    open_edges = 0
    for (a, b), count in edges.items():
        back = edges.get((b, a), 0)
        if back != count:
            open_edges += count - back

    # Druhý průchod bez zaokrouhlení: hledá hrany, které mají víc než dvě
    # plochy. Taková hrana vypadá uzavřeně (2 plochy v každém směru), ale
    # ve skutečnosti se tam dvě tělesa dotýkají hranou -- přesně to hlásí
    # trimesh jako "not watertight". Zaokrouhlení by to smazalo, proto se
    # počítá z přesných souřadnic.
    exact = defaultdict(int)
    for tri in tris:
        for i in range(3):
            exact[(tri[i], tri[(i + 1) % 3])] += 1
    non_manifold = sum(1 for c in exact.values() if c > 1)
    return open_edges, non_manifold


def components(tris):
    """Rozdělí trojúhelníky na souvislé komponenty (union-find přes vrcholy).

    Vrací seznam seznamů trojúhelníků. Pozor: booleovské operace občas
    nechají v síti plošku o nulovém objemu (např. 4 vrcholy v jedné rovině
    po koplanárním řezu). Takový útržek není těleso -- count_components()
    ho proto nepočítá.
    """
    parent = {}

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for tri in tris:
        ks = [key(p) for p in tri]
        for k in ks:
            parent.setdefault(k, k)
        union(ks[0], ks[1])
        union(ks[1], ks[2])

    groups = {}
    for tri in tris:
        groups.setdefault(find(key(tri[0])), []).append(tri)
    return list(groups.values())


def count_components(tris, eps=0.001):
    """Počet těles s nenulovým objemem; nulové plošky se ignorují."""
    return sum(1 for c in components(tris) if abs(volume(c)) > eps)


def volume(tris):
    """Objem přes divergenci: součet objemů čtyřstěnů od počátku."""
    total = 0.0
    for a, b, c in tris:
        total += (a[0] * (b[1] * c[2] - b[2] * c[1])
                  - a[1] * (b[0] * c[2] - b[2] * c[0])
                  + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
    return abs(total)


def main():
    ap = argparse.ArgumentParser(description="Kontrola STL z OpenSCADu.")
    ap.add_argument("files", nargs="+", help="STL soubory")
    ap.add_argument("--components", type=int,
                    help="požadovaný počet samostatných dílů")
    ap.add_argument("--facets-gt", type=int,
                    help="požadovaný minimální počet trojúhelníků (přísně větší)")
    ap.add_argument("--volume-lt", type=float,
                    help="objem musí být menší než tahle hodnota (mm3)")
    ap.add_argument("--volume-gt", type=float,
                    help="objem musí být větší než tahle hodnota (mm3)")
    ap.add_argument("--manifold-strict", action="store_true",
                    help="ne-manifold hrany ber jako chybu (hodí se pro "
                         "jednotlivé díly, ne pro sestavu)")
    ap.add_argument("--fit", nargs=2, type=float, metavar=("X", "Y"),
                    help="půdorys se musí vejít do X x Y mm (podložka)")
    ap.add_argument("--print-facets", action="store_true",
                    help="vypsat jen počet trojúhelníků (pro skripty)")
    args = ap.parse_args()

    problems = 0
    for path in args.files:
        tris = load_triangles(path)
        facets = len(tris)

        if args.print_facets:
            print(facets)
            continue

        xs = [p[0] for tri in tris for p in tri]
        ys = [p[1] for tri in tris for p in tri]
        zs = [p[2] for tri in tris for p in tri]
        open_edges, non_manifold = check_watertight(tris)
        comps = count_components(tris)

        print(f"soubor:        {path}")
        print(f"trojúhelníků:  {facets}")
        print(f"rozměry:       {max(xs) - min(xs):.2f} × "
              f"{max(ys) - min(ys):.2f} × {max(zs) - min(zs):.2f} mm")
        vol = volume(tris)
        print(f"objem:         {vol:.1f} mm³")
        print(f"dílů:          {comps}")
        print(f"vodotěsný:     {'ANO' if open_edges == 0 else 'NE'}"
              + ("" if open_edges == 0 else f" ({open_edges} neuzavřených hran)"))
        if non_manifold:
            print(f"ne-manifold:   {non_manifold} hran se víc než 2 plochami "
                  f"(dotýkající se tělesa)")

        if open_edges:
            problems += 1
        # Ne-manifold hrany se jen hlásí: sestava v náhledu má díly na sobě
        # (klipy, těsnění), takže je má právem. Kdo chce přísnou kontrolu,
        # přidá --manifold-strict.
        if non_manifold and args.manifold_strict:
            problems += 1
        if args.components is not None and comps != args.components:
            print(f"CHYBA: čekáno {args.components} dílů, nalezeno {comps}")
            problems += 1
        if args.fit is not None:
            fit_x, fit_y = args.fit
            if max(xs) - min(xs) > fit_x or max(ys) - min(ys) > fit_y:
                print(f"CHYBA: půdorys {max(xs)-min(xs):.1f} x "
                      f"{max(ys)-min(ys):.1f} mm se nevejde do "
                      f"{fit_x} x {fit_y} mm")
                problems += 1
        vol = volume(tris)
        if args.volume_lt is not None and vol >= args.volume_lt:
            print(f"CHYBA: objem {vol:.1f} není menší než {args.volume_lt}")
            problems += 1
        if args.volume_gt is not None and vol <= args.volume_gt:
            print(f"CHYBA: objem {vol:.1f} není větší než {args.volume_gt}")
            problems += 1
        if args.facets_gt is not None and facets <= args.facets_gt:
            print(f"CHYBA: čekáno víc než {args.facets_gt} trojúhelníků, "
                  f"nalezeno {facets}")
            problems += 1
        print()

    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
