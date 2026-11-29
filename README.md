# Rugged box v2

[![render](https://github.com/Strudlik-HAM/rugged-box-v2/actions/workflows/render.yml/badge.svg)](https://github.com/Strudlik-HAM/rugged-box-v2/actions/workflows/render.yml)

Parametrická 3D-tisknutelná krabička pro OpenSCAD — přepracovaná verze modelu
[OK1HRA](https://remoteqth.com/3d-rugged-box.php) z roku 2010.

![Zavřená krabice s gravírovaným nápisem](docs/closed.png)

*Parametric rugged box for OpenSCAD: refactored fork of OK1HRA's 2010 model
with bug fixes, compartments, a cable pocket in the lid and an engraved title.
All parts print without supports. Code comments are in Czech.*

## Co je jinak proti originálu

- **Opravené chyby** — seznam v `CHANGELOG.md`; mimo jiné záporná vnitřní výška
  víka, zahloubení jen ve třech rozích ze čtyř, nulová vůle těsnicí lišty
  a náhled, který otáčel víkem kolem počátku souřadnic místo kolem osy pantu.
- **Přihrádky ve dnu** — `sizes` (volné rozměry) nebo `grid` (počet buněk),
  se slučováním buněk do L-tvarů přes `grid_mask`.
- **Kapsa na kabely ve víku** — samostatný plochý díl na přilepení.
- **Gravírovaný nápis** na vnější ploše víka.
- **Režimy** `preview` / `print` / `pocket` / `dxf` místo přepínačů
  `arangeForPrint`, `DXFexport`, `enableBOTinside`.
- **Tolerance jako konstanty** (`fit_gap`, `play`, `hole_clear`…) a asserty,
  které u nesmyslných vstupů spadnou místo tichého vygenerování špatného dílu.

## Customizer

Parametry jsou rozdělené do skupin (`1 Rozměry krabičky` … `9 Zobrazení a barvy`),
každý má popis a tam, kde to má smysl, i rozsah nebo výčet hodnot. Odvozené
hodnoty jsou ve skupině `Hidden`, takže do formuláře nelezou.

## Jazykové varianty

| soubor | jazyk komentářů |
|---|---|
| `rugged-box-v2.scad` | čeština (původní) |
| `rugged-box-v2-en.scad` | angličtina |

Kód je v obou souborech **znak po znaku stejný**, liší se jen komentáře,
popisy v Customizeru a texty chybových hlášek. Hlídá to CI dvakrát:

1. `tools/check-lang.py` porovná oba soubory po odstranění komentářů a řetězců,
2. oba soubory se vyrenderují ve třech režimech a STL musí být **bajt na bajt
   shodné**.

Když měníš model, uprav oba soubory — nebo uprav český a anglický doladí
překlad. Rozjetí kódu CI zastaví.

## Požadavky

OpenSCAD — vyvíjeno a testováno na `openscad-nightly 2026.11.14`. Nápis na víku
používá `textmetrics()`; na verzích, které ho nemají, se nápis nevygeneruje
(zbytek modelu funguje).

## Rychlý start

1. Otevři `rugged-box-v2.scad` a v sekci 1 nastav rozměry (`inner_x`,
   `inner_y`, `wall`, `base_h`, `lid_h`).
2. `mode = "preview"` → F5 náhled, F6 plný render.
3. `mode = "print"` → F6 → *File → Export → Export as STL*.

## Režimy

| `mode` | co vyrenderuje |
|---|---|
| `preview` | dno + otevřené víko okolo skutečné osy pantu, klipy, kapsa zalevená ve víku |
| `print` | všechny díly rozložené na podložku, každý zvlášť, Z = 0 |
| `pocket` | jen kapsa (pro tisk na malé podložce) |
| `part` | jeden díl podle `part_name` (`base` / `lid` / `clip` / `pocket` / `trowel` / `gasket`) |
| `dxf` | 2D obrys panelu pro laser (vyžaduje `have_panel_base` nebo `have_panel_lid`) |

## Hlavní parametry

| parametr | výchozí | význam |
|---|---|---|
| `inner_x` / `inner_y` | 210 / 115 | vnitřní půdorys (mm) |
| `wall` | 3,5 | tloušťka stěny |
| `base_h` | 33 | vnitřní výška dna |
| `lid_h` | 14,35 | výška víka |
| `fit_gap` | 0,15 | vůle těsnicí lišty na jednu stranu |
| `play` | 0,2 | běžná montážní vůle |
| `compartments` | `"grid"` | `none` / `sizes` / `grid` |
| `comp_h` | 0 | výška přepážek (0 = plná) |
| `have_lid_pocket` | `true` | kapsa na kabely ve víku |
| `pocket_gap` | 0 | světlá výška štěrbiny (0 = maximum) |
| `lid_label_text` | `"Testovací název"` | nápis na víku (`""` = žádný) |
| `engrave` | `false` | gravírovat rozměry na dno |
| `part_name` | `"base"` | který díl exportovat v `mode = "part"` |

Výchozí nastavení dá sestavu **224 × 129 × 54,4 mm**.

## Tisk

![Tiskové rozvržení](docs/print-layout.png)

- Vše bez podpěr. Víko se tiskne vnější plochou na podložku, takže gravírovaný
  nápis vzniká v prvních vrstvách — kdo ho chce jinou barvou, vymění filament
  po 4. vrstvě.
- `mode = "print"` dá 7 dílů: dno, víko, 2 klipy, kapsu, špachtli a TPU
  těsnění. Těsnění je otočené o 90° a do jeho otvoru se vkládá kapsa se
  špachtlí, takže se rozvržení nemuselo zvětšit: **384,7 × 295,4 mm**
  (bez těsnění 397,6 × 295,4). Vejití hlídá CI (`stlcheck --fit 400 300`).
- Kapsa se lepí bočnicemi na vnitřní plochu víka; mezi deskou kapsy a víkem
  zůstane štěrbina `pocket_gap`.

## Otevřeno

![Otevřená krabice s přihrádkami 3 × 3](docs/open.png)

## Tisk na Prusa MINI+

`tools/print.sh` nařeže STL profilem z tvého PrusaSliceru a volitelně tisk
odešle do tiskárny přes PrusaLink:

```bash
cp tools/print.conf.example tools/print.conf   # doplň IP a API klíč
tools/print.sh --status                        # stav tiskárny
tools/print.sh --no-upload dist/rugged-box-v2-print.stl   # jen nařezat
tools/print.sh --nozzle 0.4 dist/rugged-box-v2-print.stl   # jiná tryska
```

- `tools/print.conf` je v `.gitignore` — obsahuje API klíč tiskárny
  (displej → Settings → Network → PrusaLink).
- PrusaSlicer ve Flatpaku spouští aplikaci **na pozadí**, takže skript na
  G-code čeká, místo aby hned hlásil chybu.
- MINI+ profily ukládají binární `.bgcode`; skript ho najde podle šablony
  názvu (`…_0.6n_0.2mm_PLA_MINIIS_16m.bgcode`) a vypíše, co vzniklo.
- Odeslání tisku se ptá na potvrzení. Bez terminálu (skript) je potřeba
  `--yes` — bezobslužné spouštění tisku neděláme záměrně.

### Tryska 0,6 mm

Výchozí tloušťky počítají s 0,4 mm tryskou. Pro 0,6 mm nastav
`pocket_plate_t = 1.8` — vyjdou přesně tři perimetry, kdežto 1,6 mm jsou dva
a tenká mezera. Ostatní stěny jsou nad 1,8 mm bezpečně.

## TPU vložka do přihrádky (volitelné)

Krabice postaví **desku** vložky do jedné buňky mřížky; co má držet, definuješ
v samostatném souboru `insert-cutouts.scad`. Ten se vkládá přes `include`,
takže kód krabice zůstává obecný — ať vložka drží VF redukce, destičky, díly
z DXF, nebo cokoli jiného.

![TPU vložka v buňce](docs/insert-in-cell.png)

| parametr | výchozí | význam |
|---|---|---|
| `have_insert` | `false` | postavit vložku |
| `insert_cell` | `[0, 0]` | buňka `[sloupec, řada]` od pantového rohu |
| `insert_t` | `12` | tloušťka desky |
| `insert_play` | `0,3` | vůle proti stěnám buňky |
| `insert_r` | `3` | poloměr rohů (krabice ho zvětší aspoň na poloměr dutiny) |

### Tvary: `insert-cutouts.scad`

Souřadnice jsou **od středu desky**: `x = ±ins_w/2`, `y = ±ins_d/2`,
`z = 0…insert_t`. Tvary se posouvají v Z na −1, aby desku protnuly (odečítají
se od plného materiálu). Můžeš použít cokoli — kruhy, obdélníky, `polygon()`,
`text()`, `import()` DXF nebo SVG.

Příklad v souboru je mřížka 4 × 2 děr 14,1 mm pro VF redukce; nahraď ho svým.
Prázdný modul = čistá deska, třeba pro nalepení jiného držáku.

```scad
module insert_cutouts() {
    for (x = [-22, 0, 22])              // tři obdélníkové kapsy
        translate([x, 0, -1]) cube([20, 30, 100], center = true);
}
```

**Krabice bez přihrádek taky funguje** (`compartments = "none"`) — pak je
„buňka" celá dutina a vložka vyjde 209,4 × 114,4 mm.

Tiskne se zvlášť (`mode = "part"`, `part_name = "insert"`), vodorovně, bez
podpěr. CI ověřuje, že se deska vejde — v obou konfiguracích
(`tests/insert-fit.scad`).

`insert-cutouts.scad` musí ležet **vedle modelu**; bez něj OpenSCAD ohlásí
`Can't find include file`.

## Těsnění z TPU (volitelné)

Drážka a lišta jsou navržené na plast na plast. Když je potřeba vyšší
vodotěsnost, vloží se do drážky TPU šňůra, kterou lišta stlačí.

![TPU těsnění v drážce dna](docs/gasket-in-place.png)

*Těsnění v pracovní poloze — v náhledu sestavy je černé, protože tam je.
Samotný díl:*

![TPU těsnění](docs/gasket.png)

| parametr | výchozí | význam |
|---|---|---|
| `have_gasket` | `true` | postavit těsnění; v náhledu se ukáže v drážce |
| `gasket_squish` | `0,25` | stlačení lištou v zavřeném stavu (0,10–0,40) |
| `gasket_play` | `0,1` | vůle ke stěnám drážky (0 = natěsno, šňůra drží sama) |
| `gasket_chamfer` | `0,4` | zkosení horní hrany (45°) |

Rozměry se nezadávají — odvodí se z drážky a lišty: volný prostor mezi dnem
drážky a hrotem lišty je `groove_h - 0,1 - rib_h` = 1,75 mm, z něj výška
přes požadované stlačení; šířka je světlost drážky u dna. Výchozí šňůra je
**1,85 mm široká a 2,33 mm vysoká**, obvod 218,8 × 123,8 mm. Střed šňůry
vychází na 6·`wall`, tedy přesně pod střed lišty.

Export samostatně (není součástí společného rozvržení — obvod by se na
podložku vedle ostatních dílů nevešel):

```bash
openscad -o gasket.stl -D 'mode="part"' -D 'part_name="gasket"' \
         -D 'have_gasket=true' rugged-box-v2.scad
```

Tisk: vodorovně, plochou na podložku, bez podpěr, výplň 100 %, 4–5 obrysů.

V náhledu sestavy je těsnění vidět v drážce dna. Víko je v náhledu otevřené,
takže nic nekoliduje; při `open_angle = 0` je šňůra o 25 % stlačená a s lištou
se vizuálně překrývá — to je fyzika, ne chyba.

CI ověřuje, že se guma do drážky opravdu vejde — průnik se zavřenou krabicí
musí zůstat pod 800 mm³, což je samo stlačení lištou (`tests/gasket-fit.scad`).

## Výstupy pro tisk a laser

`tools/export.sh` vyrenderuje všechno, co patří do Release:

| soubor | co je |
|---|---|
| `dist/rugged-box-v2-print.stl` | všech 6 dílů rozložených na podložku |
| `dist/rugged-box-v2-{base,lid,clip,pocket,trowel}.stl` | jednotlivé díly, každý zvlášť |
| `dist/rugged-box-v2-gasket.stl` | TPU těsnění do drážky (volitelné) |
| `dist/rugged-box-v2-panel-base.dxf` | obrys panelu pro laser |

Jednotlivé díly se hodí, když chceš každé části jinou výplň nebo ji tisknout
samostatně. DXF je navíc commitnutý v `exports/` — je malý a textový, takže
se dá číst v diffu. Když se model změní, spusť `tools/export.sh` a commitni
i `exports/`; CI pozná, když se rozejdou.

Skript umí i místní OpenSCAD místo docker image:

```bash
OPENSCAD=/snap/bin/openscad-nightly tools/export.sh
```

## Kopie mimo git

`tools/sync.sh [cíl]` zrcadlí projekt do jiné složky (záloha, gdrive, USB):

- zkopíruje všechno kromě `.git/` (historie) a `dist/` (mezivýstupy),
- navíc hotové STL a DXF z `dist/`, pokud existují,
- v cíli nic nemaže — starší soubory, které v projektu nejsou, zůstanou,
- **ptá se, než přepíše cizí práci** — každý sledovaný soubor, který v cíli
  existuje, porovná s projektem a pak zkouší, jestli jeho obsah zná historie
  gitu; když ne, vznikl v cíli a skript se zeptá. (Pouhé srovnání s HEAD
  nestačí — kopie o dvě verze starší by vypadala jako cizí úprava.) Bez
  terminálu (skript, CI) místo dotazu spadne, přepsat jde přes `--force`,
- na konci porovná md5 modelu v obou kopiích a spadne, když nesedí.

Bez argumentu použije výchozí cestu z hlavičky skriptu; jinde dej cíl jako
argument. Přepsat i soubory změněné v cíli: `tools/sync.sh --force [cíl]`.

## Fonty

`lid_label_text` potřebuje font, který OpenSCAD dohledá. Když chybí, vypíše
`Can't get font` a nápis se nevygeneruje. Postup, jak to ověřit a opravit
(cache fontconfigu, `OPENSCAD_FONT_PATH`), je v hlavičce `rugged-box-v2.scad`,
sekce „FONT PRO NÁPIS“.

## Changelog

`CHANGELOG.md`; podrobný seznam změn s odůvodněním je i na konci souboru
`rugged-box-v2.scad`.

## Licence a původ

Původní dílo © 2010 OK1HRA, <https://remoteqth.com/3d-rugged-box.php>,
licence CC BY-SA. Proto je i tato odvozenina pod **CC BY-SA 4.0** — viz
`LICENSE` a `NOTICE`. Původní soubor je v `upstream/` beze změny.
