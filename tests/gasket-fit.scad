// Kontrola, že se TPU těsnění vejde do drážky a že ho lišta stlačí.
//
// Renderuje se průnik těsnění v pracovní poloze se zavřenou krabicí.
// Jediný povolený přesah je stlačení lištou: při výchozím nastavení
// ~600 mm3, což je 25 % výšky šňůry. Kdyby guma zasahovala do stěn
// drážky (např. špatně odvozená šířka), objem vyskočí řádově.
//
//   openscad -o out.stl tests/gasket-fit.scad
//   python3 tools/stlcheck.py out.stl --volume-lt 800
//
// Sestava se staví s with_gasket = false, aby se do průniku nepočítalo
// i samotné těsnění z náhledu.
//
// Používá se v CI, viz .github/workflows/render.yml.

use <../rugged-box-v2.scad>

intersection() {
    gasket_in_groove();
    assembly(0, with_gasket = false);
}
