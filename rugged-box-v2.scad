/* ============================================================================
   Parametrická "rugged" krabička s víkem -- OpenSCAD

   Původní dílo:  (c) 2010 OK1HRA  --  https://remoteqth.com/3d-rugged-box.php
   Licence:       Creative Commons BY-SA (převzato beze změny)
   Tato verze:    refaktor, opravy chyb, přihrádky, kapsa, TPU těsnění a nápis.
                  Seznam změn je na konci. Anglická varianta téhož modelu:
                  rugged-box-v2-en.scad (kód musí být shodný, hlídá to CI).

   ----------------------------------------------------------------------------
   SOUBOR JE NASTAVENÝ NA TŘI UKÁZKY (každá jde vypnout jednou hodnotou):
     - ve dnu symetrická mřížka 3 x 3   -> compartments = "none"
     - ve víku kapsa na 60 % šířky      -> have_lid_pocket = false
     - TPU těsnění v drážce dna         -> have_gasket = false
   ----------------------------------------------------------------------------
   RYCHLÝ START
     1. Nastav rozměry v sekci 1 (inner_x, inner_y, wall, base_h, lid_h).
     2. Náhled sestavy:  mode = "preview"  -> F5 (rychlý), F6 (plný render).
     3. Tisk:            mode = "print"    -> F6, File/Export/Export as STL
        Panel pro laser: mode = "dxf"      -> F6, File/Export/Export as DXF
   ----------------------------------------------------------------------------
   REŽIMY (parametr mode)

     preview   dno + otevřené víko + klipy kolem skutečné osy pantu.
               Panel a špachtle jsou jen průhledná pomůcka (do exportu nejdou).
     print     díly rozložené na podložku, každý samostatně, Z = 0 na stole.
     pocket    jen kapsa (samostatný díl na přilepení do víka) -- pro tisk
               na malé podložce, kde se nevejde do společného rozvržení.
     dxf       jen 2D obrys panelu.
     part      jeden díl podle part_name (base / lid / clip / pocket /
               trowel / gasket). Pro export po dílech, kdy chceš každý soubor
               nahrát do sliceru zvlášť. Kapsa je tu totéž co mode = "pocket".
   ----------------------------------------------------------------------------
   PŘIHRÁDKY (parametry v sekci 1, výpočet v sekci 2b, geometrie v sekci 4)

     compartments = "none"    žádné přihrádky
     compartments = "sizes"   zadáš volné rozměry přihrádek v mm:
                              comp_x = [60, 60]     2 sloupce
                              comp_y = [40, 40]     2 řady (bez zápisu = 1 řada)
                              comp_fill = "last"    kam se zbytkem místa
                                                    ("last" / "scale" / "equal")
     compartments = "grid"    zadáš počet buněk, rozměry se dopočítají:
                              grid_cols = 4, grid_rows = 2   mřížka 4 x 2

     Slučování buněk do větší přihrádky: grid_mask. Řádky jako text, stejný
     znak = tatáž přihrádka, řádek 0 = strana u pantu, znak 0 = levá strana:
         grid_mask = ["AABB", "CDDB"]     -> 4 přihrádky, přihrádka B má L-tvar

     Přepážky jsou jen ve dnu (ve víku nedávají smysl).
     Nižší stěny: comp_h = 15 (0 = do plné výšky dílu).

     SOUBOR JE NASTAVENÝ NA PŘÍKLAD: symetrická mřížka 3 x 3.
     Krabice bez přihrádek = compartments = "none".
   ----------------------------------------------------------------------------
   KAPSA VE VÍKU -- samostatný díl na přilepení (zapnuto: have_lid_pocket)

     Plochá kapsa na zastrčení: deska + bočnice na třech stranách, čtvrtá
     strana je ústí se zarážkou. Lepidlem se přilepí bočnicemi na vnitřní
     plochu víka, takže mezi deskou kapsy a víkem zůstane štěrbina vysoká
     pocket_gap -- do té se zasouvají kabely, dokumenty apod.

       pocket_gap      světlá výška štěrbiny; 0 = maximální možná (12,45 mm)
                       = lid_h - pocket_plate_t - pocket_edge_gap
       layout_pocket   false = kapsa se do společného rozvržení nedá
                       (využij, když máš menší podložku)
       pocket_plate_t  tloušťka desky (1,6 mm)
       pocket_wall_t   tloušťka bočnic (2 mm)
       pocket_play     vůle proti stěnám víka (0,2 mm na stranu)
       pocket_open     kterou stranou se zasouvá [x+:x-:y+:y-]
       pocket_rib      zarážka v ústí, aby obsah nevypadl (1,5 mm)

     TISK:  mode = "pocket" -- kapsa jde na podložku deskou, bočnice i
            zarážka rostou nahoru, takže bez podpěr.
     MONTÁŽ: proužek lepidla nebo oboustranná páska na horní hrany bočnic,
            přitlačit na vnitřní plochu víka. Polohu určí stěny víka.

     POZOR na pohled: zepředu vypadá kapsa jako oranžová deska na víku --
     štěrbina je schovaná za ní a je vidět jen z boku, ze strany ústí.

     Každá kapsa je obdélník v poměrech 0..1 vůči vnitřnímu půdorysu:
         [x0, y0, x1, y1]     0,0 = levý zadní roh (u pantu), 1,1 = pravý přední
       jedna kapsa na 60 % šířky od levé strany:  [[0, 0, 0.6, 1]]
       dvě kapsy po 25 % z obou stran:            [[0, 0, 0.25, 1], [0.75, 0, 1, 1]]
       kapsa 60 % šířky uprostřed:                [[0.2, 0, 0.8, 1]]
       kapsa přes celou šířku, půl hloubky:       [[0, 0, 1, 0.5]]

     Kapsa se ořezává podle dutiny víka, takže může být až ke stěně a v rozích
     převezme zaoblení. Límec se proto kreslí jen na volných hranách -- tam,
     kde je stěna víka, límec není.

     Kapsa drží obsah, když je víko otevřené (v 120 stupních míří vnitřní
     plocha víka nahoru). Zavřená krabice má kapsy dnem vzhůru, takže obsah
     leží na tom, co je ve dně -- to je vlastnost každé kapsy ve víku.

     POZOR na pohled: kapsa je na VNITŘNÍ straně víka. Ve výchozí kameře
     náhledu se díváš na zadní stranu víka, takže ji neuvidíš. Otoč model
     (nebo pouzij kameru 0,0,30,55,0,205,700), případně se podívej shora
     v mode = "print", kde víko leží deskou dolů a kapsa se otevírá nahoru.
   ----------------------------------------------------------------------------
   JAK JE KÓD ČLENĚNÝ (pro revizi)

     1    uživatelské parametry       -- jediné místo, které se běžně mění
     2    odvozené hodnoty + asserty  -- nic needitovat, jen kontrola vstupů
     2b   výpočet rozvržení přihrádek -- čisté funkce, žádná geometrie
     3    stavební prvky              -- rounded_layer()
     4    tělo krabičky               -- plášť, dutina, lišta, klipy, přepážky
     5    samostatné díly             -- panel, klip, špachtle
     6    sestavení / rozvržení       -- co kam v náhledu a na podložce
     7    přepínač režimu
   ----------------------------------------------------------------------------
   TĚSNĚNÍ Z TPU (volitelné, have_gasket)

     Drážka a lišta jsou navržené na plast na plast -- lišta ve víku zajede
     do drážky ve dnu a spoj těsní dotykem. Když je potřeba vyšší vodotěsnost,
     vloží se do drážky měkká šňůra z TPU, kterou lišta stlačí.

       have_gasket     true = postavit šňůru jako samostatný díl
       gasket_squish   stlačení lištou (0,25 = 25 %); TPU 95A snese 20-30 %
       gasket_play     vůle ke stěnám drážky; 0 = natěsno (šňůra drží sama)
       gasket_chamfer  zkosení horní hrany 45 stupňů

     Rozměry se nezadávají -- odvodí se z drážky a lišty (viz sekce 1):
     výška ze stlačení, šířka ze světlosti drážky u dna. Při výchozím
     nastavení vyjde šňůra 1,85 mm široká a 2,33 mm vysoká.

     TISK: vodorovně, plochou na podložku, bez podpěr. Doporučená výplň
     100 %, 4-5 obrysů, žádná podpěra. Šňůra není součástí společného
     rozvržení (mode = "print") -- tiskni ji zvlášť přes
     mode = "part", part_name = "gasket".

     V náhledu sestavy šňůra je, a to v drážce dna. Víko je v náhledu
     otevřené, takže nic nekoliduje; při open_angle = 0 je šňůra stlačená
     a s lištou se vizuálně překrývá -- to je fyzika, ne chyba.
   ----------------------------------------------------------------------------
   NÁPIS NA VÍKU (parametr lid_label_text)

     Volitelný gravírovaný nápis na VNĚJŠÍ ploše víka -- "co je v krabici".
     Uvnitř by ho zakryla kapsa, venku ho přečteš na zavřené krabici.

       lid_label_text    text; prázdný = žádný nápis
       lid_label_depth   hloubka gravírování (0,8 mm = 4 vrstvy)
       lid_label_size    0 = automaticky (inner_x/16)
       lid_label_pos     posun od středu víka
       lid_label_flip    text se řeže do spodní plochy, proto se otáčí
                         o 180 stupňů; kdyby byl naopak, přepni na false

     TISK: vnější plocha víka leží na podložce, takže se nápis tiskne
     v prvních čtyřech vrstvách. Kdo chce nápis jinou barvou, vymění
     filament po 4. vrstvě.
     POZOR: potřebuje font, který je v systému. Když chybí, OpenSCAD vypíše
     "Can't get font" a nápis se nevygeneruje. Jak to ověřit a opravit je
     v changelogu, sekce FONT PRO NÁPIS (fontconfig cache, OPENSCAD_FONT_PATH).
   ----------------------------------------------------------------------------
   BARVY V NÁHLEDU (parametr show_colors; na geometrii a export nemají vliv)

     dno                      písková   col_base
     přepážky ve dnu          hnědá     col_div
     víko                     modrošedá col_lid
     límec kapsy              oranžová  col_pocket   <- označuje obrys kapsy
     těsnicí lišta na víku    zelená    col_rib
     klipy                    cihlová   col_clip
     čelní panel              šedá      col_panel

     Kapsa je oranžová (col_pocket) -- stěny i límec. Ve výchozí kameře
     náhledu se díváš na zadní stranu víka, takže ji neuvidíš; otoč model
     (nebo odkomentuj $vpr v sekci 7) a podívej se do víka.
   ----------------------------------------------------------------------------
   SOUŘADNÉ SOUSTAVY (nejčastější zdroj zmatku při revizi)

     Díly body(h, lid):   z = 0 je VNĚJŠÍ plocha, dutina začíná na z = wall.
                          U dna je z = 0 vnější dno, u víka vnější horní
                          plocha -- proto se víko při zavírání jen překlopí
                          (mirror Z) a nic se nepřepočítává.
                          Počátek = střed půdorysu, pant na -Y, klipy na +Y.

     Klip clip():         kreslen v souřadnicích ZAVŘENÉ sestavy, protože drží
                          obě poloviny současně. Pro tisk se otáčí zvlášť
                          (clip_printable()).

     Tisk print_layout(): každý díl zvlášť, Z = 0 na podložku.
   ----------------------------------------------------------------------------
   KOMENTÁŘE: každý významný modul má hlavičku "co dělá / vstupy / souřadnice".
   U netriviálních čísel je napsáno, z čeho vznikla -- aby šla dohledat.
   ============================================================================ */


// ============================================================================
// 1. UŽIVATELSKÉ PARAMETRY  (vše v mm)
// ============================================================================

/* [1 Rozměry krabičky] */
// Pozor: vnější rozměr = vnitřní + 4*wall (na každé straně dvě tloušťky
// stěny -- dutina, přechod a vnější plášť). Výchozí 210x115 => 224x129 mm.

// Vnitřní šířka krabičky (mm)
inner_x     = 210;
// Vnitřní hloubka krabičky (mm)
inner_y     = 115;
// Tloušťka stěny (mm); 2,4 - 5 mm, pod 2,4 se stěna tiskne špatně
wall        = 3.5;   // [2.4:0.1:6]
// Vnitřní výška dna (mm); musí být větší než 7*wall kvůli šroubovým věžím
base_h      = 33;    // [10:0.5:200]
// Výška víka (mm); musí být větší než 4*wall. Dřív se počítala jako
// 4,1*wall, teď je zadaná v mm -- změna tloušťky stěny ji nemění.
lid_h       = 14.35; // [8:0.5:60]

/* [2 Šroub a klipy] */
// Klipy drží víko; jejich rozměry se odvozují z délky a průměru šroubu,
// který máš k dispozici (nic dalšího se nenastavuje).

// Délka šroubu M3, který máš -- určuje délku kanálu v klipu
bolt_len    = 30;    // [10:1:80]
// Průměr závitu M3 (mm); musí být menší než wall, jinak klip neprojde stěnou
bolt_d      = 3;     // [2:0.5:5]
// Mezera mezi sousedními šroubovými bloky na stěně (mm)
clip_sup_gap = 0.3;  // [0:0.1:2]
// Klipy na obou stranách (true) nebo jen na přední (false)
two_sided   = false;

/* [3 Tolerance] */
// Vůle určují, jak snadno půjde krabička zavřít a jak těsně sedí panel.
// Menší číslo = těsnější spoj, ale větší riziko, že se díly nedají sestavit.

// Vůle těsnicí lišty na jednu stranu (mm); 0,1 - 0,25
fit_gap     = 0.15;  // [0.05:0.01:0.4]
// Běžná montážní vůle pro panel a sedla (mm)
play        = 0.2;   // [0:0.05:0.6]
// Přídavek k průchozí díře pro šroub (mm)
hole_clear  = 0.2;   // [0:0.05:0.6]
// Zúžení kuželové (samozávitné) díry (mm)
hole_taper  = 0.4;   // [0:0.1:1.5]
// Délka zahloubení pro hlavu šroubu (mm)
hole_cs_len = 5;     // [2:0.5:12]

/* [4 Přihrádky] */
// Přepážky jsou jen ve dnu (ve víku nedávají smysl).
// Výchozí stav je příklad: symetrická mřížka 3 x 3, buňka 68,67 x 37,0 mm.

// Jak se přihrádky zadávají: none = žádné, sizes = volné rozměry, grid = počet buněk
compartments = "grid";  // [none, sizes, grid]
// Tloušťka přepážky (mm); pod 1,2 mm se netiskne spolehlivě
div_t        = 2.0;     // [1.2:0.1:5]
// Přesah přepážky do stěny a dna (mm) -- spojení bez spáry
div_overlap  = 0.3;     // [0:0.1:1]
// Přepážka končí pod okrajem (mm), aby se víko nedotýkalo
div_top_clear = 0.2;    // [0:0.1:2]
// Výška přepážek (mm); 0 = do plné výšky dílu
comp_h       = 0;       // [0:1:200]

// Režim sizes: šířky sloupců zleva doprava (mm); prázdné [] = jeden sloupec
comp_x     = [60, 60];
// Režim sizes: hloubky řádků od pantové stěny (mm); prázdné [] = jeden řádek
comp_y     = [];
// Režim sizes: co se zbytkem místa -- last = poslední, scale = úměrně, equal = stejně
comp_fill  = "last";    // [last, scale, equal]

// Režim grid: počet sloupců
grid_cols  = 3;         // [1:1:10]
// Režim grid: počet řad (řádek 0 je u pantu)
grid_rows  = 3;         // [1:1:10]
// Slučování buněk: řádky jako text, stejný znak = tatáž přihrádka.
// Prázdné [] = každá buňka zvlášť. Příklad: ["AAB", "CDB"] = 3 sloupce,
// 2 řady, 4 přihrádky, přihrádka B má L-tvar.
grid_mask  = [];

/* [5 Kapsa ve víku] */
// Plochá kapsa na kabely nebo dokumentaci: deska + bočnice na třech
// stranách, lepí se na vnitřní plochu víka. Je to samostatný díl -- jako
// součást víka by deska byla 120mm most a tiskla by se jen s podpěrami.

// Postavit kapsu (samostatný díl na přilepení)
have_lid_pocket = true;
// Kapsy jako obdélníky v poměrech 0..1 vůči vnitřnímu půdorysu: [x0, y0, x1, y1].
// 0,0 = levý zadní roh (u pantu), 1,1 = pravý přední. Příklad jedné kapsy na
// 60 % šířky: [[0, 0, 0.6, 1]]. Seznam nejde editovat v Customizeru.
lid_pockets   = [[0, 0, 0.6, 1]];
// Světlá výška štěrbiny (mm); 0 = maximální možná (podle hloubky víka)
pocket_gap    = 0;      // [0:0.5:30]
// Co nechat mezi deskou kapsy a okrajem víka (mm)
pocket_edge_gap = 0.3;  // [0.1:0.05:2]
// Tloušťka desky kapsy (mm); pro 0,6mm trysku dej 1,8 (přesně 3 perimetry)
pocket_plate_t = 1.6;   // [1.2:0.2:4]
// Tloušťka bočnic kapsy (mm)
pocket_wall_t = 2.0;    // [1.2:0.2:5]
// Vůle proti stěnám víka na každou stranu (mm)
pocket_play   = 0.2;    // [0:0.05:1]
// Kterou stranou se do kapsy zasouvá: x+ = k pravému kraji
pocket_open   = "x+";   // [x+, x-, y+, y-]
// Zarážka v ústí, aby obsah nevypadl (mm); 0 = bez zarážky
pocket_rib    = 1.5;    // [0:0.5:5]
// Poloměr rohů kapsy (mm)
pocket_r      = 6;      // [0:1:20]

/* [6 TPU těsnění] */
// Drážka a lišta těsní plast na plast. Pro vyšší vodotěsnost jde do drážky
// vložit TPU šňůra, kterou lišta stlačí. Rozměry šňůry se odvozují z drážky
// a lišty, nezadávají se -- mění se jen stlačení a vůle.

// Postavit TPU těsnění (samostatný díl; v náhledu je vidět v drážce)
have_gasket    = true;
// Stlačení šňůry lištou v zavřeném stavu; 0,25 = 25 %, TPU 95A snese 20-30 %
gasket_squish  = 0.25;  // [0.1:0.01:0.4]
// Vůle ke stěnám drážky na jednu stranu (mm); 0 = natěsno, šňůra drží sama
gasket_play    = 0.1;   // [0:0.05:0.4]
// Zkosení horní hrany šňůry, 45 stupňů (mm)
gasket_chamfer = 0.4;   // [0.1:0.1:1.2]

/* [7 Nápis na víku] */
// Gravíruje se do VNĚJŠÍ plochy víka, takže je čitelný na zavřené krabici.
// Uvnitř by ho zakryla kapsa. Prázdný text = žádný nápis.
// Když se nápis neobjeví, chybí font -- v konzoli je "Can't get font".

// Co je v krabici; "" = žádný nápis
lid_label_text   = "Testovací název";
// Velikost písma (mm); 0 = automaticky (inner_x/16)
lid_label_size   = 0;    // [0:1:60]
// Hloubka gravírování do vnější plochy víka (mm)
lid_label_depth  = 0.8;  // [0.2:0.1:3]
// Posun nápisu od středu víka v mm: [x, y]
lid_label_pos    = [0, 0];
// Otočit nápis o 180 stupňů (text se řeže do spodní plochy víka);
// true = správně čitelné na zavřené krabici
lid_label_flip   = true;

/* [8 Panel a popisek dna] */
// Panel je laserované nebo tištěné čelo, které se šroubuje na šroubové
// věže uvnitř dna nebo víka. Bez zapnutého panelu režim dxf spadne na assert.

// Tloušťka panelu (mm)
panel_t          = 2;    // [1:0.1:6]
// Čelo šroubových věží pod okrajem dna (mm)
panel_inset_base = 2;    // [0.5:0.5:20]
// Totéž pro víko (mm)
panel_inset_lid  = 2;    // [0.5:0.5:20]
// Průměr šroubu panelu (mm)
panel_screw_d    = 3;    // [2:0.5:5]
// Dno má šroubové věže pro panel
have_panel_base  = false;
// Víko má šroubové věže pro panel
have_panel_lid   = false;

// Gravírovat rozměry na vnitřní stranu dna ("224x129x54.35 | 3.5 mm")
engrave        = false;
// Hloubka gravírování popisku (mm)
engrave_depth  = 0.6;    // [0.2:0.1:2]
// Velikost písma popisku (mm); 0 = automaticky
label_size     = 0;      // [0:1:60]
// Font popisku; musí to být rodina, kterou OpenSCAD vidí (Help -> Font List)
label_font     = "Tahoma:style=Bold";
// Text popisku; "" = automaticky podle rozměrů
label_text     = "";

/* [9 Zobrazení a barvy] */
// Barvy mají vliv jen na náhled, do STL ani DXF se nedostanou.

// Co se vyrenderuje (viz hlavička souboru)
mode        = "preview";  // [preview, print, pocket, part, dxf]
// Který díl pro mode = "part"
part_name   = "base";     // [base, lid, clip, pocket, trowel, gasket]
// Úhel otevření víka v náhledu (stupně)
open_angle  = 120;        // [0:1:150]
// Mezera mezi díly při tisku (mm)
layout_gap  = 6;          // [2:0.5:30]
// Dát kapsu do společného rozvržení (false = tiskni ji zvlášť v mode = "pocket")
layout_pocket = true;
// Jemnost oblouků; 1,2 odpovídá původnímu modelu ($fn = 60)
fn_scale    = 1.2;        // [0.6:0.05:2]
// Obarvovat díly v náhledu
show_colors = true;
// Barva dna
col_base    = "#D8C48A";
// Barva víka
col_lid     = "#8FA9BF";
// Barva přepážek
col_div     = "#A9713A";
// Barva kapsy
col_pocket  = "#E0762E";
// Barva těsnicí lišty
col_rib     = "#6E9B5A";
// Barva klipů
col_clip    = "#B23A2E";
// Barva panelu
col_panel   = "#8A8A8A";
// Barva TPU těsnění
col_gasket  = "#111111";
// Barva TPU vložky do přihrádky
col_insert  = "#2B2B33";

/* [10 Vložka do přihrádek] */
// Volitelná vložka z TPU do jedné buňky mřížky: deska s maticí děr, do kterých
// se předměty vmáčknou a guma je drží třením. Díra je záměrně menší než
// předmět -- o insert_grip. Počítá se pro buňku, ne pro sloučenou přihrádku.
// Příklad použití: redukce mezi VF konektory (BNC, N, SMA, PL, 7/16).

// Postavit vložku (samostatný díl; v náhledu je vidět v buňce)
have_insert   = false;
// Buňka, do které vložka patří: [sloupec, řada] od levého pantového rohu
insert_cell   = [0, 0];
// Tloušťka vložky (mm); musí být menší než vnitřní výška dna
insert_t      = 12;    // [4:0.5:40]
// Tloušťka dna děr (mm); 0 = díry průchozí
insert_floor_t = 1.6;  // [0:0.2:6]
// Průměr předmětu, pro který je díra (mm)
insert_item_d = 14.5;  // [3:0.5:60]
// O kolik je díra menší než předmět (mm na průměr) -- tohle dělá sevření
insert_grip   = 0.4;   // [0:0.1:2]
// Stěna mezi dírami (mm)
insert_wall_t = 1.6;   // [0.8:0.2:6]
// Vůle proti stěnám buňky na každou stranu (mm)
insert_play   = 0.3;   // [0:0.05:1.5]
// Rozteč děr (mm); 0 = dopočítat jako průměr díry + stěna
insert_pitch  = 0;     // [0:0.5:80]
// Poloměr rohů vložky (mm)
insert_r      = 3;     // [0:0.5:15]
// Počet děr; 0 = dopočítat, kolik se do buňky vejde
insert_cols   = 0;     // [0:1:20]
insert_rows   = 0;     // [0:1:20]

/* [Hidden] */
// Odvozené hodnoty -- v Customizeru se neukazují, mění se s parametry výše.

// délka kanálu v klipu a šířka šroubového bloku
clip_w      = bolt_len/2 - 0.6;
clip_sup_w  = bolt_len/4;

// 2. ODVOZENÉ HODNOTY A KONTROLY  -- neměnit
// ============================================================================

outer_x  = inner_x + 4*wall;                       // 224,0
outer_y  = inner_y + 4*wall;                       // 129,0
outer_h  = (wall + base_h) + (wall + lid_h);       // 54,35 zavřená krabička
// Parametry těsnění jsou v sekci 1 (skupina 6); tady se jen odvozují
// rozměry šňůry z drážky a lišty.

// Rysy přidávané k plášti nesmí končit přesně na jeho ploše. Koplanární
// dotyk dělá v síti hrany se čtyřmi plochami -- trimesh je hlásí jako
// "not watertight" a je to skutečná vada, ne artefakt. 0,2 mm ustoupení
// je na tisku nevidět a spoj je pořád spojitý (rys do stěny přesahuje).
skin_inset = 0.2;

rib_h    = 0.5*wall;                               // výška těsnicí lišty
groove_h = wall + 0.1;                             // hloubka drážky (0,1 nad okraj)
n_clips  = two_sided ? 4 : 2;

// Rozměry šňůry se neodvozují odhadnutím, ale z drážky a lišty.
//   gasket_space  volný svislý prostor mezi dnem drážky a hrotem lišty;
//                 0,1 se odečítá proto, že drážka ční 0,1 mm nad okraj
//   gasket_h      výška šňůry tak, aby ji lišta stlačila o gasket_squish
//   gasket_w      světlost drážky v nejužším místě (u dna) minus vůle
gasket_space = groove_h - 0.1 - rib_h;
gasket_h     = gasket_space/(1 - gasket_squish);
gasket_out_d = 6.5*wall + 2*fit_gap - 2*gasket_play;
gasket_in_d  = 5.5*wall - 2*fit_gap + 2*gasket_play;
gasket_w     = (gasket_out_d - gasket_in_d)/2;
// půdorys těsnění kolem středu -- vnější obrys drážky (6,5*wall) zvětšený
// o polovinu vnějšího průměru; používá to rozvržení na podložku
gasket_half_x = inner_x/2 - 2*wall + gasket_out_d/2;
gasket_half_y = inner_y/2 - 2*wall + gasket_out_d/2;

// velikost písma nápisu na víku (0 = automaticky)
lid_label_size_eff = lid_label_size == 0 ? inner_x/16 : lid_label_size;

// Světlá výška štěrbiny: 0 = co nejvíc se vejde do víka.
// Vnitřní hloubka víka je celá lid_h -- dutina jde od vnitřní plochy
// (z = wall) až po okraj (z = wall + lid_h), takže nad vnitřní plochou
// je k dispozici právě lid_h. Odečítá se jen deska kapsy a rezerva.
pocket_gap_eff = pocket_gap > 0
               ? pocket_gap
               : lid_h - pocket_plate_t - pocket_edge_gap;

// Kontroly vstupů. Při porušení OpenSCAD zastaví render s českou zprávou --
// model se nerozbije "tiše" (původní verze u špatných vstupů tiše vyráběla
// prázdno nebo tělesa pod podložkou).
assert(inner_x > 10*wall,  "inner_x je příliš malé vzhledem k wall");
assert(inner_y > 10*wall,  "inner_y je příliš malé vzhledem k wall");
assert(base_h  > 7*wall,   "base_h musí být > 7*wall (drážka + šroubové bloky)");
assert(lid_h   > 4*wall,   "lid_h musí být > 4*wall (3 vrstvy pláště + lišta)");
// pod 6,1*wall používá clip_support náhradní zakládací desku u podlahy
// platné hodnoty part_name (pro mode = "part"); search() na vektor řetězců
// se v této verzi chová jako číselné hledání, proto obyčejné porovnání
function valid_part(n) =
    n == "base" || n == "lid" || n == "clip" || n == "pocket" ||
    n == "trowel" || n == "gasket" || n == "insert";

assert(bolt_d  < wall,     "bolt_d musí být menší než wall (jinak klip neprojde stěnou)");
assert(clip_sup_w > 2*wall, "clip_sup_w je příliš úzké, zmenši průměr šroubu");
assert(fit_gap >= 0 && fit_gap < 0.6, "fit_gap mimo rozumný rozsah 0 - 0,6 mm");
assert(!have_panel_lid  || (lid_h  - panel_inset_lid  > 3.5*wall),
       "panel se do víka nevejde: sniž panel_inset_lid nebo zvyš lid_h");
assert(!have_panel_base || (base_h - panel_inset_base > 3.5*wall),
       "panel se do dna nevejde: sniž panel_inset_base nebo zvyš base_h");
assert(mode != "dxf" || have_panel_base || have_panel_lid,
       "pro mode=\"dxf\" zapni have_panel_base nebo have_panel_lid");
assert(mode != "part" || valid_part(part_name),
       "part_name musí být base, lid, clip, pocket nebo trowel");
assert(!(mode == "part" && part_name == "pocket") || have_lid_pocket,
       "part_name = \"pocket\", ale have_lid_pocket je false");
assert(!have_insert || compartments != "none",
       "vložka potřebuje přihrádky: compartments musí být \"grid\" nebo \"sizes\"");
assert(!have_insert || insert_t < base_h,
       "vložka je vyšší než vnitřní výška dna: insert_t < base_h");
assert(!have_insert || ins_hole > 2,
       "díra vložky vyšla menší než 2 mm -- zmenši insert_grip");
assert(!have_insert || ins_w > 8 && ins_d > 8,
       "buňka je na vložku moc malá (po odečtení vůle zbylo méně než 8 mm)");
assert(gasket_squish >= 0.10 && gasket_squish <= 0.40,
       "gasket_squish mimo rozumný rozsah 0,10 - 0,40");
assert(gasket_w >= 1.2,
       "šňůra by byla tenčí než 1,2 mm -- zmenši gasket_play");
assert(gasket_chamfer > 0 && gasket_chamfer < gasket_w/2,
       "gasket_chamfer musí být mezi 0 a polovinou šířky šňůry");
assert(!(mode == "part" && part_name == "gasket") || have_gasket,
       "part_name = \"gasket\", ale have_gasket je false");
assert(!(mode == "part" && part_name == "insert") || have_insert,
       "part_name = \"insert\", ale have_insert je false");


// adaptivní rozlišení oblouků: malé díry nepotřebují 60 segmentů,
// velký kužel jich potřebuje víc než malý válec
function fn_for(d) = min(96, max(18, ceil(d * 2 * fn_scale)));


// Barva jen pro přehlednost v náhledu. Na geometrii ani export nemá vliv --
// color() OpenSCAD používá pouze při kreslení, do STL/DXF se nedostane.
module tint(c) {
    if (show_colors) color(c) children(); else children();
}


// ============================================================================
// 2b. PŘIHRÁDKY -- výpočet rozvržení
// ============================================================================
// Oba režimy ("sizes" i "grid") se převádějí na stejnou mřížku buněk, takže
// geometrie je jen jedna a režimy jde i kombinovat (přesné šířky + maska).
//
//   comp_sx[i]       šířka buňky i ve směru X (bez přepážek), zdola doprava
//   comp_sy[j]       hloubka buňky j ve směru Y, od pantu (-Y) k přední stěně
//   comp_starts_*    levá / zadní hrana buňky relativně od vnitřní stěny
//   comp_grid[j][i]  znak = do které přihrádky buňka patří (stejný = spojeno)
//
// Invariant: součet buněk + (n-1) přepážek = vnitřní rozměr. O to se stará
// fit_sizes() u "sizes" a přímý vzorec u "grid".

function sum_v(v, i = 0) = i >= len(v) ? 0 : v[i] + sum_v(v, i + 1);
function min_v(v, i = 0, m = 1e9) = i >= len(v) ? m : min_v(v, i + 1, min(m, v[i]));

// doplnění šířek tak, aby s přepážkami přesně vyplnily "span"
function fit_sizes(sz, span, t, fill) =
    len(sz) == 0 ? [span] :
    let(free = span - (len(sz) - 1) * t,
        rest = free - sum_v(sz))
        fill == "scale" ? [for (s = sz) s * free / sum_v(sz)]
      : fill == "equal" ? [for (s = sz) s + rest / len(sz)]
      : [for (i = [0 : len(sz) - 1]) i == len(sz) - 1 ? sz[i] + rest : sz[i]];

// počátky buněk (relativně od vnitřní stěny)
function starts(sz, t, i = 0, acc = 0) =
    i >= len(sz) ? [] : concat([acc], starts(sz, t, i + 1, acc + sz[i] + t));

function chars(s, i = 0) = i >= len(s) ? [] : concat([s[i]], chars(s, i + 1));

// maska "každá buňka zvlášť"
function auto_mask(nx, ny) = [for (j = [0:ny-1]) [for (i = [0:nx-1]) str(j*nx + i)]];

n_comp_x = compartments == "grid"  ? grid_cols
         : compartments == "sizes" ? max(1, len(comp_x)) : 1;
n_comp_y = compartments == "grid"  ? grid_rows
         : compartments == "sizes" ? max(1, len(comp_y)) : 1;

comp_sx = compartments == "grid"  ? [for (i = [0:grid_cols-1]) (inner_x - (grid_cols-1)*div_t)/grid_cols]
        : compartments == "sizes" ? fit_sizes(comp_x, inner_x, div_t, comp_fill)
        : [inner_x];
comp_sy = compartments == "grid"  ? [for (i = [0:grid_rows-1]) (inner_y - (grid_rows-1)*div_t)/grid_rows]
        : compartments == "sizes" ? fit_sizes(comp_y, inner_y, div_t, comp_fill)
        : [inner_y];

comp_starts_x = starts(comp_sx, div_t);
comp_starts_y = starts(comp_sy, div_t);
comp_grid     = len(grid_mask) > 0 ? [for (r = grid_mask) chars(r)]
                                    : auto_mask(n_comp_x, n_comp_y);

assert(div_t >= 1.2, "div_t musí být >= 1,2 mm (3 perimetry tryskou 0,4)");
assert(compartments != "sizes" || (sum_v(comp_x) == 0 || sum_v(comp_x) + (n_comp_x-1)*div_t <= inner_x + 0.01),
       "součet comp_x + přepážky je větší než inner_x");
assert(compartments != "sizes" || (sum_v(comp_y) == 0 || sum_v(comp_y) + (n_comp_y-1)*div_t <= inner_y + 0.01),
       "součet comp_y + přepážky je větší než inner_y");
assert(len(grid_mask) == 0 || (len(grid_mask) == n_comp_y && len(grid_mask[0]) == n_comp_x),
       "grid_mask musí mít n_comp_y řádků o n_comp_x znacích");
// --- TPU vložka: rozměry odvozené z buňky, do které patří ------------------
ins_col  = min(insert_cell[0], n_comp_x - 1);
ins_row  = min(insert_cell[1], n_comp_y - 1);
ins_w    = comp_sx[ins_col] - 2*insert_play;
ins_d    = comp_sy[ins_row] - 2*insert_play;
ins_hole = insert_item_d - insert_grip;              // díra je menší než předmět
ins_pitch = insert_pitch > 0 ? insert_pitch : ins_hole + 2*insert_wall_t;
// Roh dutiny je zaoblený, takže vložka v rohové buňce musí mít aspoň stejný
// poloměr -- jinak se rohem zarazí do stěny. Vnitřní buňky mají rohy pravé,
// jim zaoblení nevadí.
ins_corner_r = (5.5*wall - 2*fit_gap)/2;
ins_r_eff    = max(insert_r, ins_corner_r + insert_play);
// kolik děr se vejde: n děr zabere n*průměr + (n-1)*stěna, proto +stěna v čitateli
ins_cols = insert_cols > 0 ? insert_cols : max(1, floor((ins_w + insert_wall_t)/ins_pitch));
ins_rows = insert_rows > 0 ? insert_rows : max(1, floor((ins_d + insert_wall_t)/ins_pitch));

assert(compartments == "none" || min_v(comp_sx) > 4*div_t, "některá přihrádka je na šířku příliš úzká");
assert(compartments == "none" || min_v(comp_sy) > 4*div_t, "některá přihrádka je na hloubku příliš úzká");
assert(lid_label_depth <= wall - 1.2,
       "nápis na víku je hlubší než deska víka: lid_label_depth <= wall - 1,2");
// Šířka textu nápisu. textmetrics() vrací v novějších verzích objekt se jmény
// (size, advance), ve starších pole [sirka, vyska, ...] -- proto ta dvojí cesta.
// Když font nejde načíst, vrací undef a kontrola se přeskočí.
function label_width(t, s, f) =
    let(m = textmetrics(t, size = s, font = f))
        is_undef(m)        ? undef
      : is_undef(m[0])     ? m.size[0]     // novější: objekt
      :                      m[0];         // starší: pole

assert(lid_label_text == ""
       || label_width(lid_label_text, lid_label_size_eff, label_font) == undef
       || label_width(lid_label_text, lid_label_size_eff, label_font) <= outer_x - 2*wall,
       "nápis na víku se nevejde na plochu víka: zmenši lid_label_size nebo zkrať text");
assert(!have_lid_pocket || pocket_gap_eff + pocket_plate_t <= lid_h + 0.01,
       "kapsa je vyšší než vnitřek víka: pocket_gap + pocket_plate_t <= lid_h");
assert(!have_lid_pocket || pocket_play < pocket_wall_t,
       "pocket_play musí být menší než tloušťka bočnic");
// každá kapsa: poměry v rozsahu 0..1 a po odečtení bočnic zbude použitelná štěrbina
if (have_lid_pocket) for (p = lid_pockets)
    assert(p[0] >= 0 && p[1] >= 0 && p[2] <= 1 && p[3] <= 1
           && (p[2] - p[0]) * inner_x > 4*pocket_wall_t + 10
           && (p[3] - p[1]) * inner_y > 4*pocket_wall_t + 10,
           "kapsa musí být [x0,y0,x1,y1] v rozsahu 0..1 a dost velká na štěrbinu");
assert(comp_h == 0 || comp_h <= base_h, "comp_h je větší než vnitřní výška dna");


// ============================================================================
// 3. ZÁKLADNÍ STAVEBNÍ PRVKY
// ============================================================================

// ---------------------------------------------------------------------------
// rounded_layer(w, d, d1, d2, h, corner_inset) -- zaoblený blok, základ všeho
//   Konvexní obal čtyř kuželů = totéž, co v originále dělal modul layer().
//
//   w, d         obrys; rohové kružnice jsou corner_inset od hrany, takže
//                při d = 4*wall a corner_inset = 2*wall vyjde vnější rozměr
//                přesně w x d -- proto jsou obě konstanty svázané s wall
//   d1 -> d2     průměr v z = 0 a v z = h:
//                  d1 == d2  svislá stěna
//                  d2 > d1   fazeta / rozšíření (sklon = atan((d2-d1)/2/h))
//                  d2 < d1   sbíhající se (těsnicí lišta, vnitřní drážka)
//   h            výška vrstvy
// ---------------------------------------------------------------------------
module rounded_layer(w, d, d1, d2, h, corner_inset = 2*wall) {
    hull() for (sx = [-1,1], sy = [-1,1])
        translate([sx*(w/2 - corner_inset), sy*(d/2 - corner_inset), 0])
            cylinder(h = h, d1 = d1, d2 = d2, $fn = fn_for(max(d1, d2)));
}


// ============================================================================
// 4. TĚLO KRABIČKY
// ============================================================================

// ---------------------------------------------------------------------------
// shell(h) -- vnější obal dílu, čtyři vrstvy nad sebou
//   h : výška dílu (base_h pro dno, lid_h pro víko)
//
//   Odspodu:  fazeta 4W -> 6W  (výška 1W)
//             svislá stěna 6W (výška h - 3W)
//             přechod 6W -> 8W (výška 1W)
//             horní lem 8W     (výška 2W)
//   Stěna se tím rozšíří z 3,5 na 7 mm, sklon přechodu je ~14 stupňů --
//   tisknutelné bez podpěr a zároveň to drží "rugged" vzhled.
//   Dutina se do obalu řeže až v body(); tady je to jen plný blok.
// ---------------------------------------------------------------------------
module shell(h) {
    translate([0, 0, 0])            rounded_layer(inner_x, inner_y, 4*wall, 6*wall, wall);
    translate([0, 0, wall])         rounded_layer(inner_x, inner_y, 6*wall, 6*wall, h - 3*wall);
    translate([0, 0, wall + h - 3*wall]) rounded_layer(inner_x, inner_y, 6*wall, 8*wall, wall);
    translate([0, 0, wall + h - 2*wall]) rounded_layer(inner_x, inner_y, 8*wall, 8*wall, 2*wall);
}

// ---------------------------------------------------------------------------
// clip_ribs(h) -- dvě podélná žebra na bočních stěnách
//   Desky na y = ±0.25*inner_y přes celou šířku. Po odečtení dutiny z nich
//   zůstanou výstupky u krajů, které srovnají kónickou stěnu do svislice
//   (drží hranu "rugged" vzhledu a ztužují stěnu u klipů).
//   Vnější rozměr inner_x + 4W = stejně jako horní lem, takže žebro je
//   s lemem v jedné rovině a nepřečnívá.
// ---------------------------------------------------------------------------
module clip_ribs(h) {
    for (sy = [-1,1]) hull() {
        // šířky o 2*skin_inset menší: hrana by jinak ležela přesně na
        // vnější (inner_x + 4*wall) i vnitřní (inner_x + 2*wall) ploše stěny
        translate([0, sy*0.25*inner_y, wall + h/2]) cube([inner_x + 4*wall - 2*skin_inset, 2*wall, h], center = true);
        translate([0, sy*0.25*inner_y, wall/2])     cube([inner_x + 2*wall - 2*skin_inset, 2*wall, wall], center = true);
    }
}

// ---------------------------------------------------------------------------
// cavity(h) -- vnitřní dutina, odečítá se z obalu
//   Začíná na z = wall (tloušťka dna) a přejíždí h+1 za okraj, aby řez
//   prošel celou stěnou a nezůstala membrána.
//   Profil 4W s corner_inset 2W = přesně inner_x x inner_y, R = 2*wall,
//   se SVISLÝMI stěnami. Na tom stojí celý výpočet přihrádek -- kdyby se
//   dutina někdy udělala kónická, musí se přepážky ořezávat v 3D.
// ---------------------------------------------------------------------------
module cavity(h) {
    translate([0, 0, wall]) rounded_layer(inner_x, inner_y, 4*wall, 4*wall, h + 1);
}

// ---------------------------------------------------------------------------
// interior_2d(delta) -- půdorys dutiny jako 2D obrys
//   Stejný tvar, jaký vyřezává cavity(), jen ve 2D. Protože jsou stěny dutiny
//   svislé, dají se přepážky celé spočítat tady a jen vytáhnout -- žádné
//   ořezávání proti 3D dutině.
//   delta > 0 obrys zvětší; používá se pro přesah přepážek do stěny, aby spoj
//   byl spojitý a nevznikla tečná (koplanární) plocha.
// ---------------------------------------------------------------------------
module interior_2d(delta = 0) {
    offset(delta = delta)
        hull() for (sx = [-1,1], sy = [-1,1])
            translate([sx*(inner_x/2 - 2*wall), sy*(inner_y/2 - 2*wall)])
                circle(d = 4*wall, $fn = fn_for(4*wall));
}

// ---------------------------------------------------------------------------
// divider_2d() -- půdorys všech přepážek
//   Jediné pravidlo: přepážka vede tam, kde mají sousední buňky RŮZNÝ znak
//   v comp_grid. Z toho automaticky vyjdou i sloučené (L) přihrádky a není
//   potřeba nic dalšího počítat.
//
//   Svislá přepážka mezi buňkami (i, j) a (i+1, j):
//     přepážka je na hranici buněk, její střed = konec buňky i + div_t/2
//   Vodorovná přepážka mezi (i, j) a (i, j+1): stejně, jen v ose Y
//
//   Přesahy:  div_t do stran  -> spoj s kolmou přepážkou
//             div_overlap     -> spoj se stěnou (až v compartment_walls)
//   Bez přesahů by se desky jen dotýkaly a CGAL by vyrobil tečnou plochu.
// ---------------------------------------------------------------------------
module divider_2d() {
    for (j = [0:n_comp_y-1], i = [0:n_comp_x-2])
        if (comp_grid[j][i] != comp_grid[j][i+1])
            translate([-inner_x/2 + comp_starts_x[i+1] - div_t/2,
                       -inner_y/2 + comp_starts_y[j] - div_t])
                square([div_t, comp_sy[j] + 2*div_t]);
    for (j = [0:n_comp_y-2], i = [0:n_comp_x-1])
        if (comp_grid[j][i] != comp_grid[j+1][i])
            translate([-inner_x/2 + comp_starts_x[i] - div_t,
                       -inner_y/2 + comp_starts_y[j+1] - div_t/2])
                square([comp_sx[i] + 2*div_t, div_t]);
}

// ---------------------------------------------------------------------------
// compartment_walls(h) -- přepážky vytažené do výšky
//   h      : výška dílu, do kterého přepážky patří (dno nebo víko)
//   Poloha : začíná div_overlap POD dnem (spoj s podlahou) a končí
//            div_top_clear POD okrajem, aby se víko nedotýkalo přepážek
//            a nevznikla koplanární plocha s hranou.
//   DŮLEŽITÉ: volá se až v body() ZA difference(), jinak by dutina přepážky
//   hned smazala (jsou uvnitř dutiny).
// ---------------------------------------------------------------------------
module compartment_walls(h) {
    hh = comp_h == 0 ? h - div_top_clear : min(comp_h, h) - div_top_clear;
    translate([0, 0, wall - div_overlap])
        linear_extrude(height = max(1, hh) + div_overlap, convexity = 4)
            intersection() {
                divider_2d();
                interior_2d(div_overlap);
            }
}

// ---------------------------------------------------------------------------
// seal_groove(h) -- drážka pro těsnicí lištu, řeže se do hrany dna
//   Profily 6.5W/7W a 5.5W/5W leží 2W od stěny, takže drážka je celá uvnitř
//   tloušťky hrany a nikdy nezasáhne do dutiny (ta končí na 4W profilu).
//   Šířka drážky = (vnější průměr - vnitřní)/2: u dna 1,75 mm, u hrany 3,5 mm
//   -- je to trapezoid, do kterého zapadne stejně tvarovaná lišta.
//   fit_gap posune oba boky od sebe, takže se lišta vejde bez tření.
//
//   POZOR na tvar zápisu: odečítá se PRSTENEC (A - B) jedním difference(),
//   ne A a B zvlášť. Kdyby se odečetlo i B, zmizel by vnitřní ret hrany
//   (~1,75 x 3,6 mm po celém obvodu = 5 400 mm3).
// ---------------------------------------------------------------------------
module seal_groove(h) {
    translate([0, 0, wall + h - wall])
        difference() {
            rounded_layer(inner_x, inner_y, 6.5*wall + 2*fit_gap, 7*wall + 2*fit_gap, groove_h);
            rounded_layer(inner_x, inner_y, 5.5*wall - 2*fit_gap, 5*wall - 2*fit_gap, groove_h);
        }
}

// ---------------------------------------------------------------------------
// seal_rib() -- těsnicí lišta na víku
//   Stejný profil jako drážka, ale bez fit_gap (lišta zůstává nominální).
//   Přidává se jako samostatné těleso MIMO difference() v body(), jinak by
//   ji dutina smazala. Zanořuje se 0,2 mm do víka, aby spoj byl spojitý
//   a nevznikla koplanární plocha s vnější plochou víka.
//
//   Geometrie: lišta je 1,75 mm vysoká v 3,6 mm hluboké drážce, takže
//   nedosedne na dno drážky -- těsní boky, ne čelo.
module seal_rib() {
    // lišta se zanořuje 0,2 mm do víka: spoj je spojitý, žádná koplanární plocha
    translate([0, 0, wall + lid_h - 0.2])
        difference() {
            rounded_layer(inner_x, inner_y, 7*wall, 6.5*wall, rib_h + 0.2);
            translate([0, 0, -0.05]) rounded_layer(inner_x, inner_y, 5*wall, 5.5*wall, rib_h + 0.25);
        }
}

// Těsnicí šňůra z TPU do drážky dna (have_gasket). Samostatný díl: tiskne se
// vodorovně, takže nepotřebuje podpěry, a do drážky se jen vloží.
// Půdorys kopíruje drážku v jejím nejužším místě (u dna) zmenšený o vůli,
// takže výš se šňůra do rozšiřujícího se profilu vejde vždy.
module gasket_2d(shrink = 0) {
    difference() {
        hull() for (sx = [-1, 1], sy = [-1, 1])
            translate([sx*(inner_x/2 - 2*wall), sy*(inner_y/2 - 2*wall)])
                circle(d = gasket_out_d - 2*shrink, $fn = fn_for(gasket_out_d));
        hull() for (sx = [-1, 1], sy = [-1, 1])
            translate([sx*(inner_x/2 - 2*wall), sy*(inner_y/2 - 2*wall)])
                circle(d = gasket_in_d + 2*shrink, $fn = fn_for(gasket_in_d));
    }
}

// Těsnění v pracovní poloze: ve dně, dosedlé na dno drážky.
// Slouží pro testy (tests/gasket-fit.scad), kde se ověřuje, že se guma
// vejde a že ji lišta stlačí. V náhledu sestavy záměrně není.
// TPU vložka do přihrádky: deska s maticí děr, do kterých se předměty
// vmáčknou. Díra je o insert_grip menší než předmět, takže je guma drží
// třením -- to je celý princip, žádné zámky ani víčka.
// Tiskne se vodorovně, dírami nahoru, bez podpěr.
module insert() {
    difference() {
        // tělo: půdorys buňky zmenšený o vůli, se zaoblenými rohy
        linear_extrude(height = insert_t, convexity = 4)
            offset(r = ins_r_eff) offset(delta = -ins_r_eff)
                square([ins_w, ins_d], center = true);

        // díry: mřížka vycentrovaná v desce, dno nechává insert_floor_t
        for (j = [0 : ins_rows - 1], i = [0 : ins_cols - 1])
            translate([(i - (ins_cols - 1)/2)*ins_pitch,
                       (j - (ins_rows - 1)/2)*ins_pitch,
                       insert_floor_t])
                cylinder(h = insert_t - insert_floor_t + 0.1,
                         d = ins_hole, $fn = fn_for(ins_hole));
    }
}

// Vložka v pracovní poloze: ve zvolené buňce, dnem na dně dutiny.
// Slouží pro náhled a pro test, že se do buňky opravdu vejde.
module insert_in_cell() {
    // 0,01 mm nad dnem dutiny: jinak leží plochou na ploše a booleovské
    // operace z toho dělají hrany "o chlup" (stejně jako u těsnění).
    translate([-inner_x/2 + comp_starts_x[ins_col] + comp_sx[ins_col]/2,
               -inner_y/2 + comp_starts_y[ins_row] + comp_sy[ins_row]/2,
               wall + 0.01])
        insert();
}

module gasket_in_groove() {
    // 0,01 mm nad dnem drážky: guma by jinak ležela přesně na dně, tedy
    // plocha na ploše. Koplanární plochy rozhodují v booleovských operacích
    // "o chlup" -- měnily počet komponent podle zaokrouhlení vstupů.
    // Na tisku ani na těsnění se 0,01 mm neprojeví.
    translate([0, 0, base_h + 0.01]) gasket();
}

module gasket() {
    straight_h = gasket_h - gasket_chamfer;

    // spodní část s plným průřezem
    linear_extrude(height = straight_h, convexity = 4) gasket_2d();

    // Zkosený vršek (45 stupňů) se staví po vrstvách. Hull() dvou prstenců
    // by nefungoval: hull je konvexní obal celého obrysu, takže by díru
    // uprostřed vyplnil deskou. Vrstvy se překrývají o 0,01 mm, aby spoj
    // byl vodotěsný.
    steps = 8;
    for (i = [0 : steps - 1])
        translate([0, 0, straight_h + i*gasket_chamfer/steps])
            linear_extrude(height = gasket_chamfer/steps + 0.01, convexity = 4)
                gasket_2d(gasket_chamfer*(i + 1)/steps);
}

// ---------------------------------------------------------------------------
// lid_label() -- gravírovaný nápis na VNĚJŠÍ ploše víka ("co je v krabici")
//   Vnější plocha víka je v jeho souřadnicích z = 0 a při tisku leží na
//   podložce -- nápis se proto tiskne v prvních vrstvách (0,8 mm = 4 vrstvy).
//   Řez jde od z = -0,1 do z = depth, takže ubírá materiál jen z povrchu.
//   Text je z vnější strany vidět zrcadlově (díváš se na řez z druhé strany),
//   proto se před vytažením zrcadlí podle X.
// ---------------------------------------------------------------------------
module lid_label() {
    translate([lid_label_pos[0], lid_label_pos[1], -0.1])
        linear_extrude(height = lid_label_depth + 0.1, convexity = 6)
            rotate([0, 0, lid_label_flip ? 180 : 0])
                text(lid_label_text,
                     font   = label_font,
                     halign = "center",
                     valign = "center",
                     size   = lid_label_size_eff);
}

// ---------------------------------------------------------------------------
// rounded_rect_2d(w, d, r) -- zaoblený obdélník se středem v počátku
//   Používá se pro kapsu a límec; offset(r) zaoblí rohy čtverce.
// ---------------------------------------------------------------------------
module rounded_rect_2d(w, d, r) {
    offset(r = r) square([w - 2*r, d - 2*r], center = true);
}

// Poměr 0..1 -> souřadnice ve dílu (0 = levá / zadní hrana dutiny)
function pocket_px(f) = -inner_x/2 + f * inner_x;
function pocket_py(f) = -inner_y/2 + f * inner_y;

// ---------------------------------------------------------------------------
// pocket_2d(p) -- půdorys jedné kapsy, oříznutý dutinou víka
//   p = [x0, y0, x1, y1] v poměrech 0..1 (viz parametry).
//   Ořez podle interior_2d(0) dělá dvě věci naráz:
//     - kapsa může končit přesně u stěny (poměr 0 nebo 1) a nikdy do ní
//       nezasáhne, ani když si poměry přeješ jinak
//     - v rozích převezme zaoblení dutiny, takže na sebe nic nekouká hranou
// ---------------------------------------------------------------------------
module pocket_2d(p) {
    intersection() {
        translate([pocket_px((p[0] + p[2]) / 2), pocket_py((p[1] + p[3]) / 2)])
            rounded_rect_2d(pocket_px(p[2]) - pocket_px(p[0]),
                            pocket_py(p[3]) - pocket_py(p[1]), pocket_r);
        interior_2d(0);
    }
}

// ---------------------------------------------------------------------------
// pocket_shape(p) -- půdorys hotové kapsy
//   Obrys kapsy oříznutý dutinou víka, zmenšený o pocket_play, aby díl šel
//   do víka volně vložit. Ořez podle dutiny zaručí, že kapsa nikdy nezasáhne
//   do stěny víka, i když poměry v lid_pockets jsou 0 nebo 1.
// ---------------------------------------------------------------------------
module pocket_shape(p) {
    offset(delta = -pocket_play) pocket_2d(p);
}

// Prahy ústí pro jednotlivé strany -- pruh, který se z bočnic ubere,
// aby kapsa zůstala z jedné strany otevřená.
module pocket_mouth(p) {
    x0 = pocket_px(p[0]) + pocket_play;
    x1 = pocket_px(p[2]) - pocket_play;
    y0 = pocket_py(p[1]) + pocket_play;
    y1 = pocket_py(p[3]) - pocket_play;
    if (pocket_open == "x+")       translate([x1 - pocket_wall_t, -1000]) square([2000, 2000]);
    else if (pocket_open == "x-")  translate([-1000, -1000]) square([x0 + pocket_wall_t + 1000, 2000]);
    else if (pocket_open == "y+")  translate([-1000, y1 - pocket_wall_t]) square([2000, 2000]);
    else                           translate([-1000, -1000]) square([2000, y0 + pocket_wall_t + 1000]);
}

// ---------------------------------------------------------------------------
// pocket_insert(p) -- samostatný díl kapsy na přilepení do víka
//   Tvar: deska + bočnice na třech stranách, čtvrtá strana otevřená (ústí),
//   v ústí zarážka. Skládá se takhle:
//     z = 0                    deska (pocket_plate_t) -- tiskne se na podložku
//     z = plate_t .. +gap      bočnice (pocket_wall_t) -- jejich horní hrany
//                              se lepí na vnitřní plochu víka
//   Štěrbina mezi deskou a plochou víka je pocket_gap vysoká, obsah se
//   zasouvá ústím a zarážka ho drží, aby nevypadl.
//   TISK: deskou dolů, bočnice i zarážka rostou nahoru => bez podpěr.
//   MONTÁŽ: tenký proužek lepidla (nebo oboustranná páska) na horní hrany
//   bočnic, přitlačit na vnitřní plochu víka. Poloha je daná stěnami víka.
// ---------------------------------------------------------------------------
module pocket_insert(p) {
    // deska
    linear_extrude(height = pocket_plate_t, convexity = 4) pocket_shape(p);
    // bočnice na třech stranách (čtvrtá = ústí)
    translate([0, 0, pocket_plate_t])
        linear_extrude(height = pocket_gap_eff, convexity = 4)
            difference() {
                difference() {
                    pocket_shape(p);
                    offset(delta = -pocket_wall_t) pocket_shape(p);
                }
                pocket_mouth(p);
            }
    // zarážka v ústí -- proužek na desce, který zúží vstup
    if (pocket_rib > 0)
        translate([0, 0, pocket_plate_t])
            linear_extrude(height = min(pocket_rib, pocket_gap_eff - 0.5), convexity = 4)
                intersection() {
                    difference() {
                        pocket_shape(p);
                        offset(delta = -pocket_rib) pocket_shape(p);
                    }
                    pocket_mouth(p);
                }
}

// Rozměry hotové kapsy (bez vůle) -- pro rozvržení na podložku
function pocket_w(p) = pocket_px(p[2]) - pocket_px(p[0]) - 2*pocket_play;
function pocket_d(p) = pocket_py(p[3]) - pocket_py(p[1]) - 2*pocket_play;
// po otočení o 90 stupňů se šířka a hloubka prohodí
function pocket_wpx(p, rot) = (rot == 0 || rot == 180) ? pocket_w(p) : pocket_d(p);
function pocket_hpx(p, rot) = (rot == 0 || rot == 180) ? pocket_d(p) : pocket_w(p);
// počátek i-té kapsy v rozvržení (řadí se za sebe s mezerou layout_gap)
function pocket_dx(i, rot) =
    i <= 0 ? 0
           : pocket_dx(i - 1, rot) + pocket_wpx(lid_pockets[i-1], rot) + layout_gap;

// kapsa posazená levým zadním rohem do počátku (pro rozvržení)
module pocket_part_at(p) {
    translate([-(pocket_px(p[0]) + pocket_play), -(pocket_py(p[1]) + pocket_play), 0])
        tint(col_pocket) pocket_insert(p);
}

// ---------------------------------------------------------------------------
// pocket_layout() -- rozvržení kapes na podložku
//   Kapsy se tisknou zvlášť od víka (mode = "pocket"), protože se lepí
//   až po vytištění. Skládají se vedle sebe s mezerou layout_gap.
// ---------------------------------------------------------------------------
module pocket_layout(x0 = 0, rot = 0) {
    for (i = [0 : len(lid_pockets) - 1]) {
        p = lid_pockets[i];
        // po otočení o 90 stupňů leží díl v x = -d..0, proto se posouvá
        // až ve vnější translate (posun uvnitř rotate by se otočil taky)
        translate([x0 + pocket_dx(i, rot) + (rot == 90 ? pocket_d(p) : 0),
                   -pocket_hpx(p, rot) / 2, 0])
            rotate([0, 0, rot])
                pocket_part_at(p);
    }
}

// ---------------------------------------------------------------------------
// clip_reliefs(h) -- vybrání ve víku pro hroty klipů
//   Klip má na víku dva laloky (3.5*bolt_d + 2 průměr), do kterých zapadne.
//   Bez vybrání by hrot narazil do plné stěny víka a nešel zaklapnout.
// ---------------------------------------------------------------------------
module clip_reliefs(h) {
    for (s = two_sided ? [-1,1] : [1])
        translate([inner_x*0.25, s*(inner_y/2 + 2*wall), wall + h - 3.5*wall])
            rotate([0,90,0]) cylinder(h = clip_w + 0.6, d = 3.5*bolt_d + 2,
                                     center = true, $fn = fn_for(3.5*bolt_d + 2));
    if (two_sided) for (s = [-1,1])
        translate([-inner_x*0.25, s*(inner_y/2 + 2*wall), wall + h - 3.5*wall])
            rotate([0,90,0]) cylinder(h = clip_w + 0.6, d = 3.5*bolt_d + 2,
                                     center = true, $fn = fn_for(3.5*bolt_d + 2));
}

// ---------------------------------------------------------------------------
// hinge_lobe(h) -- lalok pantu na víku
//   Jen u jednostranných klipů (two_sided == false), jinak pant nahrazují
//   klipy na obou stranách. Lalok má díru na šroub, který prochází i hákem
//   ve dně -- dohromady tvoří osu, kolem které se víko otáčí (viz swing()).
module hinge_lobe(h) {
    difference() {
        hull() {
            translate([0, -inner_y/2 - 3.5*wall, wall + h])
                rotate([0,90,0]) cylinder(h = clip_w, d = 3*wall, center = true, $fn = fn_for(3*wall));
            translate([0, -inner_y/2 - 2*wall, wall + h - wall])
                cube([clip_w, 0.1, 2*wall], center = true);
        }
        translate([0, -inner_y/2 - 3.5*wall, wall + h])
            rotate([0,90,0]) cylinder(h = clip_w + 1, d = bolt_d + hole_clear,
                                     center = true, $fn = fn_for(bolt_d));
    }
}

// ---------------------------------------------------------------------------
// screw_hole(len, d, pos) -- otvor pro šroub M3
//   len : délka bloku, otvor je o 1 mm delší, aby prošel na obě strany
//   d   : průměr závitu, díra je d + hole_clear (průchozí)
//   pos : orientace kužele pro samořezný šroub:
//           0 = válcový průchozí
//           1 = zužuje se k -X (d1 úzký, d2 široký)
//           2 = zužuje se k +X
//   Kužel zajistí, že šroub jde zašroubovat z jedné strany a v úzkém konci
//   si vyřeže závit -- proto "conical holes for screw without nuts".
// ---------------------------------------------------------------------------
module screw_hole(len, d, pos) {
    h = len + 1;
    if (pos == 1)
        rotate([0,90,0]) cylinder(h = h, d1 = d - hole_taper, d2 = d + hole_clear, center = true, $fn = fn_for(d));
    else if (pos == 2)
        rotate([0,90,0]) cylinder(h = h, d1 = d + hole_clear, d2 = d - hole_taper, center = true, $fn = fn_for(d));
    else
        rotate([0,90,0]) cylinder(h = h, d = d + hole_clear, center = true, $fn = fn_for(d));
}

// ---------------------------------------------------------------------------
// clip_support(h, lid, hole_pos) -- šroubový blok na boční stěně
//   Do něj se zaklapne klip, který drží víko. Existuje na dně i na víku;
//   liší se jen výškou laloků, protože víko je nižší.
//   lid      : false = dno, true = víko
//   hole_pos : orientace kuželové díry na šroub (viz screw_hole)
//
//   Lokální proměnné (odvozené z h, aby to sedělo pro dno i víko):
//     z_out    výška horního laloku          = h - 1.5W nad dnem
//     z_in     výška dolního laloku (díra)   = h - 3W (dno) / h - 3.5W (víko)
//              Víko se při zavírání překlápí, takže se jeho lokální souřadnice
//              zrcadlí; rozdíl 0,5W právě vyrovná 3W na 3,5W, aby díra ve víku
//              v zavřeném stavu sedla na horní konec klipu (48,75) a díra
//              ve dnu na dolní konec (26,0).
//     y_out    střed laloku, 2W za vnitřní stěnou
//     y_hinge  poloha háku pantu, 3.5W za vnitřní stěnou (= strana -Y)
//     seed_z   zakládací deska, na kterou se hull "chytí" i na protější
//              straně; u nízkého víka (h < 6.1W) leží deska až u podlahy
//     sides    na které strany se bloky dělají (+Y vždy, -Y při two_sided)
// ---------------------------------------------------------------------------
module clip_support(h, lid, hole_pos) {
    z_out   = wall + h - 1.5*wall;                 // horní lalok
    z_in    = wall + h - (lid ? 3.5 : 3.0)*wall;   // dolní lalok (= díra)
    y_out   = inner_y/2 + 2*wall;
    y_hinge = inner_y/2 + 3.5*wall;
    seed_z  = wall + h - 6*wall;
    sides   = two_sided ? [-1,1] : [1];

    difference() {
        union() {
            // nosník s laloky
            hull() {
                for (s = sides) translate([0, s*y_out, z_out])
                    rotate([0,90,0]) cylinder(h = clip_sup_w, d = 3*wall, center = true, $fn = fn_for(3*wall));
                for (s = sides) translate([0, s*y_out, z_in])
                    rotate([0,90,0]) cylinder(h = clip_sup_w, d = 3*wall, center = true, $fn = fn_for(3*wall));
                // zakládací deska: zajistí, že hull spojí i protilehlou stranu
                if (!lid || h > 6.1*wall)
                    translate([0, 0, seed_z]) cube([clip_sup_w, inner_y + 4*wall, 1], center = true);
                else if (two_sided)
                    translate([0, 0, 0.5]) cube([clip_sup_w, inner_y + 4*wall, 1], center = true);
                else
                    translate([0, 0.5*wall, 0.5]) cube([clip_sup_w, inner_y + 3*wall, 1], center = true);
            }
            // hák pantu (jen dno a jen jednostranné klipy)
            if (!lid && !two_sided) hull() {
                translate([0, -y_hinge, wall + h])
                    rotate([0,90,0]) cylinder(h = clip_sup_w, d = 3*wall, center = true, $fn = fn_for(3*wall));
                translate([0, -y_out, wall + h - wall])
                    cube([clip_sup_w, 0.1, 3*wall], center = true);
            }
            // páteř po celé délce stěny
            // totéž co clip_ribs: hrany by ležely na vnější (inner_y + 4*wall)
            // a vnitřní (inner_y + 2*wall) ploše stěny
            hull() {
                translate([0, 0, wall + h/2]) cube([clip_sup_w, inner_y + 4*wall - 2*skin_inset, h], center = true);
                translate([0, 0, wall/2])     cube([clip_sup_w, inner_y + 2*wall - 2*skin_inset, wall], center = true);
            }
        }
        // závitové díry pro šrouby klipů
        translate([0, y_out, z_in]) screw_hole(clip_sup_w, bolt_d, hole_pos);
        if (two_sided) translate([0, -y_out, z_in]) screw_hole(clip_sup_w, bolt_d, hole_pos);
        // díra pro čep pantu
        if (!lid && !two_sided) translate([0, -y_hinge, wall + h]) screw_hole(clip_sup_w, bolt_d, hole_pos);
    }
}

// ---------------------------------------------------------------------------
// clip_blocks(h, lid) -- čtyři bloky rozmístěné po stěnách
//   Dva páry symetricky kolem středu (0.25 * inner_x), protože klipy jsou
//   na kraji víka. Pořadí hole_pos 0,1,2,0 je převzaté z originálu: dva
//   prostřední bloky mají kuželovou samořeznou díru, krajní průchozí.
//   Beze změny -- je to funkční detail, který ověří až vytištěný díl.
// ---------------------------------------------------------------------------
module clip_blocks(h, lid) {
    cx  = inner_x*0.25;
    off = clip_w/2 + clip_sup_w/2 + clip_sup_gap;
    translate([ cx + off, 0, 0]) clip_support(h, lid, 0);
    translate([ cx - off, 0, 0]) clip_support(h, lid, 1);
    translate([-cx + off, 0, 0]) clip_support(h, lid, 2);
    translate([-cx - off, 0, 0]) clip_support(h, lid, 0);
}

// ---------------------------------------------------------------------------
// label() -- gravírovaný popisek s rozměry
//   Řeže se do z = wall - engrave_depth, tedy engrave_depth hluboko do
//   VNITŘNÍ plochy dílu -- u dna i u víka (u víka je to plocha, na kterou
//   se díváš po otevření; ven se nedostane). Otočení 180 stupňů je
//   z originálu (text se má číst při pohledu do krabice od klipů); kdyby
//   ti přišel vzhůru nohama, stačí ten jeden rotate([0,0,180]) odebrat.
//   Text i font jdou přepsat parametry label_text / label_font / label_size.
//   Když font v systému není, OpenSCAD vypíše "Can't get font" a
//   nevygeneruje nic -- pak nastav engrave = false nebo jiný font.
// ---------------------------------------------------------------------------
module label() {
    txt = label_text == ""
        ? str(outer_x, "x", outer_y, "x", outer_h, " | ", wall, " mm")
        : label_text;
    rotate([0,0,180])
        translate([0, 0, wall - engrave_depth])
            linear_extrude(height = engrave_depth + 2*wall, convexity = 6)
                text(txt,
                     font   = label_font,
                     halign = "center",
                     valign = "center",
                     size   = label_size == 0 ? inner_x/16 : label_size);
}

// ---------------------------------------------------------------------------
// panel_bosses(body_h, inset) -- šroubové věže pro čelní panel
//   (v originále fourSupport(); přejmenováno, aby název říkal, k čemu to je)
//   body_h : vnitřní výška dílu, inset : o kolik je čelo věží pod okrajem
//            -> zz = body_h - inset je výška věží nad dnem
//
//   Co se odečítá (všechny děti difference jsou záporné objemy!):
//     - úkos: kužel, který srovná vnitřní rohy. A/B je poloviční úhlopříčka
//       vnitřku zmenšeného o 3W, D/E totéž s 0.5W -> kužel se zužuje nahoru
//       a u kraje dna zmizí ve stěně (proto se věže dole "ztrácejí")
//     - kapsy panel_gusset() u čelních stěn
//     - 4x díra na šroub + zahloubení z čela věže
//     - pokračování těsnicí drážky přes věže (opět jako prstenec, viz
//       seal_groove)
//   Věže samotné jsou jediné kladné těleso (union na začátku).
// ---------------------------------------------------------------------------
module panel_bosses(body_h, inset) {
    zz = body_h - inset;                    // výška věží nad dnem
    zt = wall + zz;                         // čelo věží

    difference() {
        union() {
            // 4 rohové věže
            for (mx = [-1,1], my = [-1,1]) hull() {
                translate([mx*(inner_x/2 - 2*wall), my*(inner_y/2 - 2*wall), wall])
                    cylinder(h = zz, d = 3*wall, $fn = fn_for(3*wall));
                translate([mx*(inner_x/2 - 1*wall), my*(inner_y/2 - 1*wall), wall])
                    cylinder(h = zz, d = 3*wall, $fn = fn_for(3*wall));
            }
        }
        // úkos: kužel, který srovná vnitřní rohy (odečítá se!)
        A = inner_x/2 - 3*wall;
        B = inner_y/2 - 3*wall;
        D = inner_x/2 - 0.5*wall;
        E = inner_y/2 - 0.5*wall;
        translate([0, 0, wall])
            cylinder(h = zz + 0.1, d1 = 2*sqrt(D*D + E*E), d2 = 2*sqrt(A*A + B*B),
                     $fn = fn_for(2*sqrt(D*D + E*E)));
        // kapsy pro výztuhy u čelních stěn (též odečítané)
        panel_gusset(zz);
        mirror([0,1,0]) panel_gusset(zz);
        // otvory pro šrouby panelu
        for (mx = [-1,1], my = [-1,1]) {
            translate([mx*(inner_x/2 - 2*wall), my*(inner_y/2 - 2*wall), wall + 0.1])
                cylinder(h = zz + 0.1, d = panel_screw_d - 0.3, $fn = fn_for(panel_screw_d));
            // zahloubení z čela věže -- u všech čtyř rohů stejně
            translate([mx*(inner_x/2 - 2*wall), my*(inner_y/2 - 2*wall), zt + 0.1 - hole_cs_len])
                cylinder(h = hole_cs_len, d1 = panel_screw_d - 0.3, d2 = panel_screw_d + 0.2,
                         $fn = fn_for(panel_screw_d));
        }
        // pokračování těsnicí drážky přes věže (opět prstenec)
        translate([0, 0, wall + body_h - wall])
            difference() {
                rounded_layer(inner_x, inner_y, 6.5*wall + 2*fit_gap, 7*wall + 2*fit_gap, groove_h);
                rounded_layer(inner_x, inner_y, 5.5*wall - 2*fit_gap, 5*wall - 2*fit_gap, groove_h);
            }
    }
}

// Kapsa pro výztuhu u čelní stěny: 10 x wall x 10 blok s 20stupňovým
// seříznutím. Je to záporný objem -- vykrajuje do věží úzkou kapsu.
module panel_gusset(zz) {
    difference() {
        translate([-5, inner_y/2, wall + zz]) rotate([180,0,0]) cube([10, wall, 10]);
        translate([-6, inner_y/2 - wall, wall + zz]) rotate([200,0,0]) cube([12, wall*1.5, 12]);
    }
}

// ---------------------------------------------------------------------------
// body(h, lid) -- celý díl: dno nebo víko
//   h   : vnitřní výška dílu (base_h / lid_h)
//   lid : false = dno, true = víko
//
//   Souřadnice: z = 0 je vnější plocha dílu, dutina začíná na z = wall.
//   U dna je to vnější dno, u víka vnější horní plocha (víko se při zavírání
//   jen překlopí, viz lid_closed()). Pant je na -Y, klipy na +Y.
//
//   Pořadí operací je podstatné:
//     1. difference(): obal + žebra + klipy - dutina - drážka/vybrání - popisek
//     2. pak už jen ADDITIVNÍ části: lišta, věže panelu, přepážky.
//        Kdyby byly uvnitř difference(), dutina by je smazala.
// ---------------------------------------------------------------------------
module body(h, lid) {
    tint(lid ? col_lid : col_base)
    difference() {
        union() {
            shell(h);
            clip_ribs(h);
            clip_blocks(h, lid);
            if (lid && !two_sided) {
                translate([ inner_x*0.25, 0, 0]) hinge_lobe(h);
                translate([-inner_x*0.25, 0, 0]) hinge_lobe(h);
            }
        }
        if (lid) clip_reliefs(h); else seal_groove(h);
        cavity(h);
        // popisek na víku se s kapsou vynechá: stěny kapsy by text přerušily
        if (engrave && !(lid && have_lid_pocket)) label();
        // volitelný nápis na vnější ploše víka
        if (lid && lid_label_text != "") lid_label();
    }
    if (lid) tint(col_rib) seal_rib();
    if (lid ? have_panel_lid : have_panel_base)
        tint(lid ? col_lid : col_base) panel_bosses(h, lid ? panel_inset_lid : panel_inset_base);
    if (compartments != "none" && !lid) tint(col_div) compartment_walls(h);
}


// ============================================================================
// 5. SAMOSTATNÉ DÍLY
// ============================================================================

// ---------------------------------------------------------------------------
// panel_plate() -- čelní panel (destička 2 mm se čtyřmi dírami)
//   Profil 4W - 2*play = o 0,2 mm menší než dutina na každou stranu, takže
//   do krabice volně zapadne. Rozteč děr je stejná jako u šroubových věží.
//   V režimu "dxf" se z něj jen promítne obrys (viz dxf_export).
// ---------------------------------------------------------------------------
module panel_plate() {
    difference() {
        rounded_layer(inner_x, inner_y, 4*wall - 2*play, 4*wall - 2*play, panel_t);
        for (mx = [-1,1], my = [-1,1])
            translate([mx*(inner_x/2 - 2*wall), my*(inner_y/2 - 2*wall), -0.1])
                cylinder(h = panel_t + 0.2, d = panel_screw_d + hole_clear, $fn = fn_for(panel_screw_d));
    }
}

// ---------------------------------------------------------------------------
// clip(h, hump) -- pružný klip, který drží víko
//   h    : výška dna (base_h) -- klip sahá od dna přes víko, takže se
//          odvozuje z výšky dna, ne z parametrů klipu
//   hump : výška záchytného pupku (0,5 mm), který zapadne za hranu
//
//   Souřadnice: KRESLEN V ZAVŘENÉ SESTAVĚ (y = +strana klipů, z = výška nad
//   dnem), protože drží obě poloviny současně -- proto se v náhledu otáčí
//   spolu s víkem a pro tisk se otáčí zvlášť (clip_printable).
//   Osa šroubového kanálu leží v ose X.
//
//   Konstrukce: dvě koule/laloky (3.5*D) spojené krkem (1.25*D) a zúženým
//   ramenem; odečítají se z nich kanál na šroub a zářezy, které tvoří pružinu.
//   Koeficienty 3.5 / 1.25 / 1.125 jsou násobky PRŮMĚRU ŠROUBU (D), ne
//   tloušťky stěny -- pozor při čtení, wall se v tomto modulu používá jen
//   na posuny (2*wall, 3*wall, 5*wall).
// ---------------------------------------------------------------------------
module clip(h, hump = 0.5) {
    cx = inner_x*0.25;
    y0 = inner_y/2 + 2*wall;
    D  = bolt_d;

    difference() {
        union() {
            translate([cx, y0, wall + h + 3.5*wall]) rotate([0,90,0])
                cylinder(h = clip_w, d = 3.5*D, center = true, $fn = fn_for(3.5*D));
            hull() {
                translate([cx, y0 + 1.125*D, wall + h + 3.5*wall]) rotate([0,90,0])
                    cylinder(h = clip_w, d = 1.25*D, center = true, $fn = fn_for(1.25*D));
                translate([cx, y0 + 1.125*D, wall + h - 3.0*wall]) rotate([0,90,0])
                    cylinder(h = clip_w, d = 1.25*D, center = true, $fn = fn_for(1.25*D));
            }
            hull() {
                translate([cx, y0 + 1.125*D, wall + h - 3.0*wall]) rotate([0,90,0])
                    cylinder(h = clip_w, d = 1.25*D, center = true, $fn = fn_for(1.25*D));
                translate([cx, inner_y/2 + 2.5*wall + 1.125*D, wall + h - 5.0*wall]) rotate([0,90,0])
                    cylinder(h = clip_w, d = 1.25*D, center = true, $fn = fn_for(1.25*D));
            }
            translate([cx, y0, wall + h - 3.0*wall]) rotate([0,90,0])
                cylinder(h = clip_w, d = 3.5*D, center = true, $fn = fn_for(3.5*D));
        }
        // --- záporné objemy klipu ---
        //   první řez: průchozí kanál na šroub v horním laloku
        //   hull níže: válcový kanál mezi laloky
        //   další tři hull: štěrbina, která oddělí pružné rameno od těla
        //   poslední řez: oko, za které se rameno ohne (hump = pupík)
        translate([cx, y0, wall + h + 3.5*wall]) rotate([0,90,0])
            cylinder(h = clip_w + 0.4, d = D + 0.4, center = true, $fn = fn_for(D));
        hull() {
            translate([cx, y0, wall + h]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
            translate([cx, y0, wall + h - 3.0*wall]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
        }
        hull() {
            translate([cx, y0 - 3.5/6*D, wall + h - 3.0*wall + hump]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
            translate([cx, y0, wall + h - 3.0*wall]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
        }
        hull() {
            translate([cx, y0 - 3.5/6*D, wall + h - 3.0*wall + hump]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
            translate([cx, y0 - 3.5/2*D, wall + h - 3.0*wall - hump]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
        }
        hull() {
            translate([cx, y0 - 3.5/2*D, wall + h - 3.0*wall - hump - D/2]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
            translate([cx, y0 - 3.5/2*D, wall + h - 3.0*wall - hump - D]) rotate([0,90,0])
                cylinder(h = clip_w + 0.4, d = D, center = true, $fn = fn_for(D));
        }
        translate([cx, y0 - 3.5/2*D, wall + h - 3.0*wall + 3.5/2*D]) rotate([0,90,0])
            cylinder(h = clip_w + 0.4, d = 3.5*D, center = true, $fn = fn_for(3.5*D));
    }
}

// ---------------------------------------------------------------------------
// sealing_trowel() -- špachtle na těsnicí tmel
//   Pomocný díl z původního návrhu: hlavice (koule 20 mm) a planžeta
//   s vyříznutou štěrbinou. Tiskne se vlevo od dna (viz print_layout).
//   Na funkci krabičky nemá vliv, dá se z rozvržení vyhodit.
// ---------------------------------------------------------------------------
module sealing_trowel() {
    hull() {
        translate([0, 20, 0]) cylinder(h = 4, d = 20, $fn = fn_for(20));
        translate([-5, 0, 0]) cube([10, 1, 2], center = false);
    }
    rotate([-90,0,0])
        translate([0, -0.5, -wall])
            difference() {
                intersection() {
                    hull() {
                        translate([0,  wall, 0]) cylinder(h = wall, d1 = wall*0.5, d2 = wall, $fn = fn_for(wall));
                        translate([0, -wall, 0]) cylinder(h = wall, d1 = wall*0.5, d2 = wall, $fn = fn_for(wall));
                    }
                    cube([wall*1.5, 1, wall*3], center = true);
                }
                cube([wall*1.5, 1.1, wall + 0.2], center = true);
            }
}

// ---------------------------------------------------------------------------
// clip_printable() -- klip otočený pro tisk (kanál na šroub svisle)
//   Dvě otočení kolem os: -90 kolem Z a +90 kolem Y převedou klip
//   ze souřadnic zavřené sestavy do polohy, kdy stojí na podložce a díra
//   na šroub je svislá -- tiskne se bez podpěr.
//   Vnitřní translate je referenční bod transformace a leží UPROSTŘED
//   půdorysu klipu, ne v jeho rohu; proto se v print_layout() přidává
//   rezerva 3*wall, aby se klipy nedotýkaly ostatních dílů.
module clip_printable() {
    rotate([0,0,-90]) rotate([0,90,0])
        translate([-inner_x*0.25 - clip_w/2,
                   -inner_y/2 - 2.5*wall + 1.125*bolt_d,
                   -wall - base_h + 5*wall + 0.625*bolt_d])
            clip(base_h, 0.5);
}


// ============================================================================
// 6. SESTAVENÍ / ROZVRŽENÍ
// ============================================================================

// ---------------------------------------------------------------------------
// OSA PANTU
//   Střed šroubu v háku dna i v laloku víka. Obě díry mají v zavřeném stavu
//   stejnou polohu, takže je to skutečná osa otáčení:
//     hinge_y = -(inner_y/2 + 3.5*wall)   ... 3.5W za vnitřní stěnou (strana -Y)
//     hinge_z = wall + base_h             ... výška hrany dna
//   Originál otáčel víkem kolem počátku souřadnic, což při 120 stupních
//   poslalo víko dnem ven (Z = -8,9) -- odtud oprava č. 7 v changelogu.
// ---------------------------------------------------------------------------
hinge_y = -(inner_y/2 + 3.5*wall);
hinge_z = wall + base_h;

// ---------------------------------------------------------------------------
// swing(a) -- otočí děti kolem osy pantu o úhel a (stupně)
//   Skládá se jako translate(P) * rotate(a) * translate(-P), což je otáčení
//   kolem bodu P; P = [0, hinge_y, hinge_z]. Kladný úhel víko otevírá nahoru.
// ---------------------------------------------------------------------------
module swing(a) {
    // translate(P) rotate(a) translate(-P) otáčí kolem bodu P
    translate([0, hinge_y, hinge_z]) rotate([a, 0, 0]) translate([0, -hinge_y, -hinge_z])
        children();
}

// ---------------------------------------------------------------------------
// lid_closed() -- víko v zavřené poloze
//   Překlopení (mirror Z) + posun na (wall + base_h) + (wall + lid_h) = 54,35:
//   dosedací plocha víka tak padne přesně na hranu dna a vnější plocha víka
//   je nahoře. Totéž číslo je v outer_h, takže se to nemůže rozejít.
// ---------------------------------------------------------------------------
module lid_closed() {
    translate([0, 0, (wall + base_h) + (wall + lid_h)]) mirror([0,0,1]) {
        body(lid_h, true);
        // kapsa v pracovní poloze: bočnice se dotýkají vnitřní plochy víka,
        // deska je od ní pocket_gap daleko -- mezi nimi je štěrbina.
        // Dvojí mirror se vyruší, takže ve světě stačí posun.
        if (have_lid_pocket)
            for (p = lid_pockets)
                translate([0, 0, wall + pocket_gap_eff + pocket_plate_t]) mirror([0,0,1])
                    tint(col_pocket) pocket_insert(p);
    }
}

// ---------------------------------------------------------------------------
// assembly(angle) -- náhled sestavy
//   Dno stojí v počátku, víko je překlopené (lid_closed) a otočené kolem
//   skutečné osy pantu (swing). Klipy se otáčejí s víkem, protože v lalocích
//   víka zůstávají zaháknuté i při otevření.
//   Panel a špachtle mají v náhledu jen orientační význam ("%" = průhledné,
//   do exportu se nedostanou).
// ---------------------------------------------------------------------------
// with_gasket / with_insert: kreslit i TPU díly. Parametry existují proto,
// že testy vůle (tests/*-fit.scad) potřebují sestavu BEZ nich -- jinak by
// počítaly díl sám se sebou.
module assembly(angle, with_gasket = have_gasket, with_insert = have_insert) {
    body(base_h, false);

    // Těsnění leží v drážce dna. V náhledu je vidět, protože víko je
    // otevřené -- ve zavřeném stavu (open_angle = 0) je o 25 % stlačené,
    // takže by se s lištou vizuálně překrývalo. To je fyzika, ne chyba,
    // ale do exportu se v takovém stavu nehodí.
    if (with_gasket) tint(col_gasket) gasket_in_groove();
    if (with_insert) tint(col_insert) insert_in_cell();

    // víko i klipy se otáčejí kolem skutečné osy pantu
    swing(angle) {
        lid_closed();
        for (x = [0, -inner_x/2]) translate([x, 0, 0]) tint(col_clip) clip(base_h, 0.5);
    }

    %translate([inner_x/2 + wall, inner_y/2 + 2*wall, 0]) rotate([60,0,0]) sealing_trowel();
    if (have_panel_base || have_panel_lid)
        %translate([0, inner_y/2 + 3.5*wall, -panel_t]) tint(col_panel) panel_plate();
}

// ---------------------------------------------------------------------------
// print_layout() -- díly rozložené na podložku
//   Dno v počátku, víko pod ním (mezera layout_gap od spodní hrany),
//   klipy vpravo, špachtle vlevo. Všechny díly jsou samostatná tělesa,
//   Z = 0 na podložku, žádné podpěry.
//   Pozor na velikost podložky: s kapsou je rozvržení ~398 x 295 mm
//   (kapsa se otáčí o 90 stupňů, aby zabrala méně na šířku), bez kapsy
//   275 x 295 mm. Na 300 x 300 podložku dej layout_pocket = false a kapsu
//   vytiskni zvlášť v mode = "pocket".
// ---------------------------------------------------------------------------
module print_layout() {
    body(base_h, false);

    // víko pod dnem: mezera od spodní hrany dílu
    translate([0, -(inner_y + 8.5*wall + layout_gap), 0]) body(lid_h, true);

    // klipy vpravo, rezerva 3*wall kvůli vnitřnímu referenčnímu bodu
    clip_px = inner_x/2 + 2*wall + layout_gap + 3*wall;
    for (i = [0 : n_clips - 1])
        translate([clip_px + (i >= 2 ? clip_w + layout_gap : 0),
                   (i % 2) * (3*clip_w + layout_gap), 0])
            tint(col_clip) clip_printable();

    // Pravý sloupec: těsnění otočené o 90 stupňů. Po otočení má půdorys
    // 2*gasket_half_y na šířku a 2*gasket_half_x na výšku, takže se vejde
    // do pásu vpravo od klipů a nepřeteče šířku podložky.
    // Těsnění je jen tenký prstenec, proto se do jeho otvoru vkládá kapsa
    // i špachtle -- rozvržení se tím nemusí zvětšovat.
    // Střed v Y je zvolený tak, aby horní hrana těsnění ležela v Y = 0,
    // tedy aby nepřesáhla horní hranu dna (rozhoduje o hloubce rozvržení).
    gask_cx = clip_px + clip_w + layout_gap + gasket_half_y;
    gask_cy = -gasket_half_x;

    // otvor uvnitř těsnění (poloviny rozměrů)
    nest_x = gasket_half_y - gasket_w;
    nest_y = gasket_half_x - gasket_w;

    if (have_gasket) {
        translate([gask_cx, gask_cy, 0])
            rotate([0, 0, 90]) tint(col_gasket) gasket();

        // kapsa v horní části otvoru, špachtle pod ní
        pkt_d = pocket_d(lid_pockets[0]);   // po otočení rozměr v X
        pkt_w = pocket_w(lid_pockets[0]);   // po otočení rozměr v Y
        pkt_cy = gask_cy + nest_y - layout_gap - pkt_w/2;

        if (have_lid_pocket && layout_pocket)
            translate([0, pkt_cy, 0])
                pocket_layout(gask_cx - pkt_d/2, 90);

        // špachtle: lokální půdorys je X -10..10, Y -1,6..30, proto se
        // posouvá o tyhle hodnoty, aby její roh sedl na zvolené místo
        translate([gask_cx - 10,
                   gask_cy - nest_y + layout_gap + 1.6, 0])
            sealing_trowel();

    }

    // bez těsnění zůstává kapsa i špachtle tam, kde byly dřív
    if (!have_gasket) {
        if (have_lid_pocket && layout_pocket)
            pocket_layout(clip_px + 3*wall + layout_gap, 90);
        translate([-(inner_x/2 + 2*wall + layout_gap + 10), 0, 0])
            sealing_trowel();
    }
}

// Jeden díl pro export (mode = "part"). Důvod: společný STL z print_layout()
// je pro slicer jeden objekt, takže u něj nejde nastavit jiná výplň nebo
// orientace pro každou část. Tady se vyrenderuje jen part_name, vždy
// s podstavou na Z = 0 a v orientaci, v jaké se tiskne.
module part_export() {
    if      (part_name == "base")   tint(col_base) body(base_h, false);
    else if (part_name == "lid")    tint(col_lid)  body(lid_h, true);
    else if (part_name == "clip")   tint(col_clip) clip_printable();
    // kapsa jde stejnou cestou jako mode = "pocket", aby byl výstup shodný
    else if (part_name == "pocket") pocket_layout(0, 0);
    else if (part_name == "trowel") sealing_trowel();
    else if (part_name == "gasket") tint(col_gasket) gasket();
    else if (part_name == "insert") tint(col_insert) insert();
}

// ---------------------------------------------------------------------------
// dxf_export() -- 2D obrys panelu pro laser/plotr
//   projection(cut = true) řeže v rovině Z = 0, proto se panel posune o půl
//   tloušťky dolů, aby řez prošel jeho středem a obrys vyšel jednou.
module dxf_export() {
    projection(cut = true) translate([0, 0, -panel_t/2]) panel_plate();
}


// ============================================================================
// 7. PŘEPÍNAČ REŽIMU
// ============================================================================

// Když se po otevření díváš na zadní stranu víka a nevidíš kapsu,
// odkomentuj tenhle trojřádek -- OpenSCAD kameru nastaví při každém renderu.
// $vpt = [0, 0, 30];
// $vpr = [55, 0, 205];
// $vpd = 700;

// Tady se rozhodne, co se vyrenderuje. Nic jiného v souboru se nespouští,
// takže se dají funkce a moduly výše bezpečně číst i mimo kontext.
if      (mode == "print")  print_layout();
else if (mode == "part")   part_export();
else if (mode == "dxf")    dxf_export();
else if (mode == "pocket") pocket_layout(0, 0);
else                       assembly(open_angle);


/* ============================================================================
   ZMĚNY PROTI ORIGINÁLU (rudged-box.scad)

   OPRAVY CHYB
   1. FrontPanelEmbedmentDepthTop = 8+27 (35 mm) bylo větší než výška víka
      (14,35 mm). Výraz heightTOP - 35 = -20,65 šel do cylinder(h=-20,65),
      což OpenSCAD tiše zahodí -> enableTOPinside=1 nevygenerovalo žádné věže
      a dva "center support" bloky skončily 27 mm pod podložkou.
      Nyní: panel_inset_lid (výchozí 2 mm) + assert.
   2. Zahloubení pro šrouby panelu bylo jen v jednom rohu nahoře, ve třech
      dole u dna (překlep v kopírovaných blocích). Nyní u všech čtyř shodně.
   3. fourSupport používal globální heightBOT i pro víko -> drážka by se
      řezala ve výšce dna. Nyní parametr body_h.
   4. Těsnicí lišta a drážka měly shodný profil = nulová vůle (nominálně
      i 0,05 mm přesah). Nyní konstanta fit_gap.
   5. Gravírovaný text uváděl heightTOP+heightBOT (47,35 mm), což není ani
      vnitřní (43,35) ani vnější (54,35) výška. Nyní skutečné vnější rozměry.
   6. Chyběl jakýkoli assert; mezní podmínky byly jen v komentářích.

   PARAMETRY
   + fit_gap, play, hole_clear, hole_taper, hole_cs_len jako pojmenované
     tolerance; dřív rozeseté literály 0,4 / 0,2 / 0,3 / 0,6.
   + lid_h v mm (dřív 4,1*thickness, změna tloušťky měnila i víko).
   + engrave / engrave_depth / label_font / label_text + lid_label_*
     (text / size / depth / pos / flip) pro nápis na víku.
   + layout_gap místo magických posunů 5*thickness a 30*thickness.
   + fn_scale + funkce fn_for(d): adaptivní počet segmentů (dřív 30/60/160/400).
   + two_sided místo disableHINGE (název odpovídá významu).
   + mode "preview"/"print"/"dxf" místo arangeForPrint + DXFexport.

   STRUKTURA
   + smyčky for a mirror místo zkopírovaných bloků (4x šroubové oko,
     6x clipSupport, 4x hull ve fourSupport, 2x lalok pantu).
   + panel_bosses/panel_gusset místo fourSupport s pevnými globály.
   + prázdné difference(){union(){...}} a zbytky %/# odstraněny.
   + těsnicí lišta se zanořuje 0,2 mm do víka (spojitý spoj, žádná
     koplanární plocha; dřív se lišta jen dotýkala stěny víka).

   PŘIHRÁDKY (nová funkce)
   + compartments = "none" / "sizes" / "grid". Oba režimy se převádějí
     na společnou mřížku buněk (comp_sx, comp_sy, comp_grid); přepážka
     se kreslí jen tam, kde se sousední buňky liší, takže slučování do
     L-tvarů vyjde samo přes grid_mask (např. ["AABB", "CDDB"]).
   + Přepážky jsou svislé desky spočítané ve 2D profilu dutiny (ta je
     prizmatická, takže 3D je zbytečné); přidávají se až PO odečtení
     dutiny, jinak by je dutina smazala.
   + div_overlap 0,3 mm do stěny i dna => spojité spojení, žádná tečná
     plocha; div_top_clear 0,2 mm pod okrajem => víko na přepážky nedosedá.
   + comp_h = 0 (plná výška) nebo nižší stěny. Přepážky jsou jen ve dnu;
     ve víku nemají smysl, proto tam žádný přepínač není.
   + Výchozí nastavení souboru je příklad: symetrická mřížka 3 x 3
     (devět stejných přihrádek), včetně zápisu stejné věci přes "sizes".

   KAPSA VE VÍKU (nová funkce) -- samostatný díl na přilepení
   + have_lid_pocket + lid_pockets: seznam kapes jako obdélníky v poměrech
     0..1 vůči vnitřnímu půdorysu -- kapsa jde přisadit ke straně nebo jich
     udělat víc (např. 25 % z každé strany). Výchozí stav: kapsa zapnutá
     jako ukázka (stejně jako mřížka 3 x 3 ve dnu).
   + Kapsa je plochá štěrbina: deska + bočnice na třech stranách, ústí na
     čtvrté. Lepí se bočnicemi na vnitřní plochu víka, štěrbina pocket_gap
     vznikne mezi deskou kapsy a víkem. Zarážka v ústí (pocket_rib) brání
     vypadnutí obsahu.
   + Proč samostatný díl: jako součást víka by deska kapsy byla 120mm most
     a tiskla by se jen s podpěrami. Samostatně se tiskne deskou na podložku
     a bočnice rostou nahoru => bez podpěr.
   + mode = "pocket" vyrenderuje jen kapsu; v náhledu je kapsa zalevená
     ve víku (lid_closed), aby byla vidět v pracovní poloze.
   + Obrys kapsy se ořezává podle dutiny víka: může být až ke stěně a
     v rozích převezme zaoblení, takže nikdy nezasáhne do stěny.
   + Popisek na víku se při zapnuté kapse vynechává.

   BARVY V NÁHLEDU (nová funkce)
   + show_colors + col_* : každá část má v náhledu i v F6 vlastní barvu,
     aby se dalo na díly odkázat v popisu. color() geometrii ani export
     neovlivňuje -- do STL/DXF se nedostane.
   + Vlastní vybrání kapsy je díra, takže obarvit nejde; její obrys
     označuje oranžový límec (col_pocket).

   NÁPIS NA VÍKU (nová funkce)
   + lid_label_text / _size / _depth / _pos / _flip: volitelný gravírovaný
     nápis na vnější ploše víka. Prázdný text = vypnuto, výchozí stav.
   + Řeže se 0,8 mm do vnější plochy, takže se tiskne v prvních vrstvách
     (vnější plocha víka leží při tisku na podložce).
   + Otočení: text se řeže do spodní plochy víka, takže se otáčí o 180
     stupňů (lid_label_flip). Ověřeno renderem všech čtyř variant:
     bez otočení a se zrcadlením je nápis vzhůru nohama nebo zrcadlově.

   TĚSNĚNÍ Z TPU (nová funkce, volitelné)
   + have_gasket + gasket_squish / gasket_play / gasket_chamfer: šňůra do
     stávající drážky dna, kterou lišta na víku stlačí. Pro vyšší
     vodotěsnost než plast na plast.
   + Rozměry se neodhadují, ale odvozují: gasket_space = groove_h - 0,1 -
     rib_h = 1,75 mm volného prostoru, z něj výška přes požadované stlačení
     (2,33 mm při 25 %) a šířka ze světlosti drážky u dna (1,85 mm s vůlí
     0,1 mm na stranu). Střed šňůry vychází na 6*wall, tedy přesně pod
     střed lišty -- to není náhoda, obojí vychází ze stejných obrysů.
   + Tiskne se vodorovně (linear_extrude půdorysu), takže bez podpěr;
     vršek má 45stupňové zkosení, aby se guma snáz vmáčkla do drážky.
   + Ve společném rozvržení (mode = "print") je těsnění otočené o 90 stupňů
     a do jeho otvoru se vkládá kapsa i špachtle -- těsnění je jen tenký
     prstenec, takže se rozvržení nemuselo zvětšit: 384,7 x 295,4 mm
     (dřív 397,6 x 295,4 bez těsnění). Hlídá to CI (stlcheck --fit 400 300).
   + V náhledu sestavy je vidět v drážce dna (černá, col_gasket) -- víko
     je v náhledu otevřené, takže nekoliduje. Při open_angle = 0 je šňůra
     stlačená a s lištou se vizuálně překrývá; to je fyzika, ne chyba.
   + have_gasket je ve výchozím stavu true, aby byla v náhledu vidět.
     Pro krabici bez těsnění stačí přepnout na false.

   TPU VLOŽKA DO PŘIHRÁDKY (nová funkce, volitelné)
   + have_insert + insert_cell: deska s maticí děr do jedné buňky mřížky.
     Předměty se do děr vmáčknou a guma je drží třením -- díra je o insert_grip
     menší než předmět. Příklad: redukce mezi VF konektory (BNC, N, SMA, PL).
   + Rozměry se odvozují z buňky: šířka a hloubka = comp_sx/comp_sy minus
     2*insert_play, počet děr = kolik se vejde při rozteči průměr díry +
     insert_wall_t. Výchozí nastavení dá 4 x 2 díry 14,1 mm do buňky
     68,7 x 37 mm.
   + Poloměr rohů musí být aspoň poloměr dutiny (ins_corner_r =
     (5,5*wall - 2*fit_gap)/2), jinak se vložka v rohové buňce zarazí do
     zaoblené stěny. Našel to test: kolize 60,5 mm3 v rohu.
   + Vložka leží 0,01 mm nad dnem dutiny ze stejného důvodu jako těsnění --
     jinak leží plochou na ploše.
   + Do společného rozvržení nepatří: v otvoru těsnění už je kapsa a špachtle
     a jinde místo není. Export zvlášť, part_name = "insert".
   + tests/insert-fit.scad v CI: průnik vložky se sestavou musí být nula.
     Negativní kontrola (insert_play = -1) dá 1121 mm3, takže test má zuby.

   CUSTOMIZER A JAZYKOVÉ VARIANTY
   + Sekce 1 je rozdělená do skupin [1 Rozměry krabičky] az
     [9 Zobrazení a barvy], každý parametr má popis na vlastním řádku
     a tam, kde to má smysl, rozsah nebo výčet hodnot. Odvozené hodnoty jsou
     ve skupině Hidden, takže do formuláře nelezou.
   + lid_h je zadané v mm (14,35) místo 4,1*wall: Customizer zobrazí jen
     literály, výraz by v něm nebyl.
   + Anglická varianta rugged-box-v2-en.scad. Kód musí být znak po znaku
     shodný, lišit se smí jen komentáře a texty assertů -- hlídá to
     tools/check-lang.py v CI, spolu s porovnáním vyrenderované geometrie.

   EXPORT PO DÍLECH (nová funkce)
   + mode = "part" + part_name (base / lid / clip / pocket / trowel):
     vyrenderuje jen jeden díl, s podstavou na Z = 0 a v orientaci, v jaké
     se tiskne. Proč: společné rozvržení z print_layout() je pro slicer
     jeden objekt, takže u něj nejde nastavit výplň nebo orientaci pro
     každou část zvlášť. Kapsa jde stejnou cestou jako mode = "pocket",
     aby byl výstup shodný.
   + tools/export.sh vyrenderuje všechny výstupy pro Release do dist/
     (společné rozvržení, pět dílů, DXF); umí přes docker image nebo
     místní binárku (OPENSCAD=/cesta/k/openscad).
   + exports/rugged-box-v2-panel-base.dxf je v gitu: malý textový soubor,
     který se dá číst v diffu. CI hlídá rozjetí proti modelu (výstup je
     mezi verzemi OpenSCADu byte-identický, ověřeno 2026.11.14 vs 2026.11.23).

   FONT PRO NÁPIS (poznámka k prostředí, ne k modelu)
   + label_font musí fontconfig dohledat. Na tomto stroji byla cache
     fontconfigu poškozená: fc-match vracel na cokoli
     OpenDyslexic-Bold.woff a FreeType .woff nenačte, takže text() hlásilo
     "Can't get font" i pro fonty, které OpenSCAD ve svém seznamu viděl.
     Oprava: odsunout ~/.cache/fontconfig a spustit fc-cache -f.
   + Snap má přesměrovaný domov (Help/About: User Documents Path je
     ~/snap/<balíček>/<revize>), takže jeho fontconfig má vlastní cache
     a oprava v ~/.cache se ho netýká. Funguje zkopírovat .ttf do
     ~/snap/openscad-nightly/<revize>/.local/share/fonts -- to je první
     cesta v "OpenSCAD font path" (tamtéž v Help/About).
   + Trvale: kopie fontů v ~/.local/share/fonts a proměnná OPENSCAD_FONT_PATH
     na tuhle složku přes ~/.config/environment.d/*.conf (GUI) a ~/.bashrc
     (terminál). Ověřeno testem s prázdným fontconfigem: proměnná výchozí
     seznam ROZŠIŘUJE, ne nahrazuje (Liberation Sans i Carlito se pořád našly).
   + Kontrola, že text opravdu vstoupil do geometrie: Facets 9996 s nápisem
     proti 7278 bez -- rozdíl 2718 trojúhelníků pro "Testovací název".
     Varování "Can't get font" v konzoli znamená, že se nevygeneroval.
   + textmetrics() v nightly 2026.11 vrací objekt {size, advance}, ne pole.
     Funkce label_width() proto zkouší obojí (m.size[0], jinak m[0]);
     se zápisem metrics[0] vycházelo porovnání undefined <= number.

   OPRAVA: NÁVRH NA PLAŠTI (skin_inset)
   + Rysy přidávané k plášti končily přesně na jeho ploše -- vnější
     (inner_x + 4*wall), vnitřní (inner_x + 2*wall) i čelní. Koplanární
     dotyk dělá v síti hrany se čtyřmi plochami; trimesh (nezávislá
     validace) je hlásí jako "not watertight". Pro tisk to nevadilo, ale
     je to skutečná vada, ne artefakt měření.
   + Nová konstanta skin_inset = 0,2 mm: šířky rysů se zmenší o 2*skin_inset,
     takže hrana skončí 0,2 mm pod plochou. Spoj zůstane spojitý (rys do
     stěny pořád přesahuje), na tisku to není vidět. Týká se clip_ribs
     a páteře v clip_support.
   + Výsledek: víko z 8 ne-manifold hran (4 fyzické) na 4 (2 fyzické),
     dno je čisté. Zbylé dvě hrany jsou v žebru, které vniká do dutiny:
     v místě, kde se boční plocha žebra potkává se stěnou dutiny.
   + Varianta s mezerou (žebro 0,2 mm od stěny) se zkoušela a ZAMÍTLA:
     ubere 0,45 % objemu víka a 1,0 % dna, ale hlavně zruší dotyk žebra se
     stěnami (924 mm2 u dna, 402 mm2 u víka). Lokálně tím stěna ztratí
     výztuhu: průřez stěna+žebro má 96,5 mm4/mm proti 3,57 mm4/mm holé
     stěny, tedy ~27x. A vytahování trimesh nespraví -- mesh je pak sice
     topologicky uzavřený (E = 3F/2, Euler -12), ale trimesh slije 46 párů
     vrcholů vzdálených 1,8e-15 mm (float32 v STL), čímž vzniknou duplicitní
     plochy a hlásí "not watertight" dál. Proto zůstává varianta
     s žebrem ve stěně; 2 hrany jsou zdokumentovaná kosmetická vada.
   + stlcheck.py nově počítá ne-manifold hrany z přesných souřadnic
     (zaokrouhlení by je smazalo); otevřené hrany dál se zaokrouhlením,
     to léčí vlasové trhliny z float32.

   OPRAVA NÁHLEDU
   7. Víko se otáčelo kolem počátku souřadnic, ne kolem osy pantu
      (y = -69,75, z = 36,5). Při open_angle = 120 vycházelo Z = -8,9,
      takže víko procházelo dnem a vyčnívalo pod podložku. Nyní modul
      swing() otáčí kolem skutečné osy; při 60-150 stupních je průnik
      víka a dna nulový (ověřeno booleanem pro 0/30/60/90/120/150).
   ============================================================================ */
