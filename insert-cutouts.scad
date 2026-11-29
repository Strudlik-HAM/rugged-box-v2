// ============================================================================
//  Tvary, které se vyříznou z TPU vložky do přihrádky
// ============================================================================
//  Tenhle soubor je jediné místo, kde se definuje, co vložka drží. Rugged box
//  ho vkládá přes `include` a výsledek odečte od desky vložky -- takže tvary
//  tady jsou jediné, co kdy budeš u vložky měnit.
//
//  SOUŘADNICE (vztahují se k desce vložky, ne ke krabici):
//    x = -ins_w/2 .. +ins_w/2    střed desky je (0, 0)
//    y = -ins_d/2 .. +ins_d/2    (ins_w a ins_d najdeš v Customizeru jako
//                                 odvozené hodnoty, nebo je spočítá krabice
//                                 z buňky: comp_sx/comp_sy - 2*insert_play)
//    z = 0 (spodní plocha) .. insert_t (horní plocha)
//
//  Tvary piš jako MODUL `insert_cutouts()`. Můžeš použít cokoli: kruhy,
//  obdélníky, polygony, `text()`, `import()` DXF nebo SVG, jiné .scad soubory.
//  Odečítá se to od plného materiálu, takže tvar musí desku protnout (ne
//  jenom ležet na povrchu) -- proto se tvary běžně posouvají v Z na -1.
//
//  PŘÍKLAD NÍŽ: mřížka děr pro VF redukce (BNC, N, SMA, PL). Nahraď ho svým.
// ============================================================================

// průměr předmětu a o kolik má být díra menší (sevření gumou)
item_d = 14.5;
grip   = 0.4;
// stěna mezi dírami a počet děr
wall_t = 1.6;
cols   = 4;
rows   = 2;
// tloušťka dna děr; 0 = průchozí díry (předmět pak vypadne spodem)
floor_t = 1.6;

hole_d = item_d - grip;
pitch  = hole_d + wall_t;

module insert_cutouts() {
    // díry 4 x 2, vycentrované; začínají ve dně, takže vespod zůstane
    // materiál -- předmět nepropadne. Pro průchozí díry dej floor_t = 0.
    for (j = [0 : rows - 1], i = [0 : cols - 1])
        translate([(i - (cols - 1)/2)*pitch,
                   (j - (rows - 1)/2)*pitch,
                   floor_t])
            cylinder(h = 100, d = hole_d, $fn = 48);
}

// ----------------------------------------------------------------------------
//  Co jde snadno napsat místo toho (jen příklady, odkomentuj a uprav):
//
//  Obdélníkové kapsy pro destičky:
//    module insert_cutouts() {
//        for (x = [-22, 0, 22])
//            translate([x, 0, -1]) cube([20, 30, 100], center = true);
//    }
//
//  Tvar z DXF (nakresli v Inkscape/Fusion a vyexportuj):
//    module insert_cutouts() {
//        translate([0, 0, -1]) linear_extrude(height = 100)
//            import("moje-vyřezy.dxf");
//    }
//
//  Několik různých průměrů v jedné vložce:
//    module insert_cutouts() {
//        for (p = [[-20, 0, 14.5], [0, 0, 8], [20, 0, 20]])
//            translate([p[0], p[1], -1])
//                cylinder(h = 100, d = p[2] - 0.4, $fn = 48);
//    }
//
//  Vložka bez výřezů (čistá deska, třeba pro nalepení jiného držáku):
//    module insert_cutouts() { }
// ----------------------------------------------------------------------------
