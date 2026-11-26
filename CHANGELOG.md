# Changelog

Formát volně podle [Keep a Changelog](https://keepachangelog.com/cs/1.1.0/).
Podrobný seznam změn s odůvodněním je i na konci souboru `rugged-box-v2.scad`.

## [2.0] -- 2026-11-26

### Opraveno
- vnitřní výška víka vycházela záporně (`heightTOP - 2*thickness` s obráceným znaménkem)
- zahloubení šroubových děr bylo jen ve třech rozích ze čtyř
- `fourSupport` používal globální výšku dna místo předávané hodnoty
- těsnicí lišta a drážka měly shodný profil, tedy nulovou vůli
- popisek uváděl výšku, která není ani vnitřní, ani vnější
- náhled otáčel víkem kolem počátku souřadnic místo kolem osy pantu
  (při 120° procházelo víko dnem a vyčnívalo pod podložku)
- chyběly asserty; mezní podmínky byly jen v komentářích

### Přidáno
- přihrádky ve dnu: `compartments = "sizes"` / `"grid"`, slučování buněk
  do L-tvarů přes `grid_mask`
- kapsa na kabely ve víku jako samostatný díl (`have_lid_pocket`, `lid_pockets`)
- gravírovaný nápis na vnější ploše víka (`lid_label_*`)
- barvy dílů v náhledu (`show_colors`, `col_*`)
- režimy `preview` / `print` / `pocket` / `dxf`
- pojmenované tolerance `fit_gap`, `play`, `hole_clear`, `hole_taper`, `hole_cs_len`
- adaptivní počet segmentů `fn_for(d)`

### Změněno
- `lid_h` v mm místo násobku tloušťky stěny
- `two_sided` místo `disableHINGE`, `mode` místo `arangeForPrint` + `DXFexport`
- opakované bloky nahrazeny smyčkami a `mirror()`
