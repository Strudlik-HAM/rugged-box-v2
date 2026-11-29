// Kontrola, že se TPU vložka vejde do buňky přihrádky.
//
// Renderuje se průnik vložky v pracovní poloze se sestavou (bez těsnění
// a bez vložky, aby se nepočítala sama se sebou). Musí vyjít nula --
// vložka má vůli insert_play proti stěnám buňky, takže se přepážek ani
// stěn nemá dotýkat. Kdyby se vůle ztratila (moc velká vložka), objem
// vyskočí a test spadne.
//
//   openscad -o out.stl -D 'have_insert=true' tests/insert-fit.scad
//   python3 tools/stlcheck.py out.stl --volume-lt 1
//
// Používá se v CI, viz .github/workflows/render.yml.

use <../rugged-box-v2.scad>

intersection() {
    insert_in_cell();
    assembly(0, with_gasket = false, with_insert = false);
}
