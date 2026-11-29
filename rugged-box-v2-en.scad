/* ============================================================================
   Parametric "rugged" box with a lid -- OpenSCAD

   Original work: (c) 2010 OK1HRA  --  https://remoteqth.com/3d-rugged-box.php
   License:       Creative Commons BY-SA (taken over unchanged)
   This version:  refactor, bug fixes, compartments, pocket, TPU gasket and label.
                  The change list is at the end. Czech original of the same model:
                  rugged-box-v2.scad (the code must be identical, CI checks it).

   ----------------------------------------------------------------------------
   THE FILE IS SET UP WITH THREE SHOWCASES (each can be switched off with one value):
     - symmetrical 3 x 3 grid in the base -> compartments = "none"
     - pocket over 60 % of the lid width  -> have_lid_pocket = false
     - TPU gasket in the base groove      -> have_gasket = false
   ----------------------------------------------------------------------------
   QUICK START
     1. Set the dimensions in section 1 (inner_x, inner_y, wall, base_h, lid_h).
     2. Assembly preview: mode = "preview"  -> F5 (fast), F6 (full render).
     3. Print:            mode = "print"    -> F6, File/Export/Export as STL
        Laser panel:     mode = "dxf"      -> F6, File/Export/Export as DXF
   ----------------------------------------------------------------------------
   MODES (parameter mode)

     preview   base + open lid + clips around the real hinge axis.
               Panel and trowel are only a transparent aid (they are not exported).
     print     parts laid out on the build plate, each separate, Z = 0 on the bed.
     pocket    only the pocket (a separate part to be glued into the lid) -- for
               printing on a small plate where it does not fit the common layout.
     dxf       only the 2D panel outline.
     part      one part per part_name (base / lid / clip / pocket /
               trowel / gasket). For per-part export when you want to load each
               file into the slicer separately. The pocket here is the same as mode = "pocket".
   ----------------------------------------------------------------------------
   COMPARTMENTS (parameters in section 1, computation in 2b, geometry in 4)

     compartments = "none"    no compartments
     compartments = "sizes"   you enter free compartment sizes in mm:
                              comp_x = [60, 60]     2 columns
                              comp_y = [40, 40]     2 rows (omitted = 1 row)
                              comp_fill = "last"    where the leftover space goes
                                                    ("last" / "scale" / "equal")
     compartments = "grid"    you enter the cell count, the sizes are computed:
                              grid_cols = 4, grid_rows = 2   grid 4 x 2

     Merging cells into a bigger compartment: grid_mask. Rows as text, the same
     character = the same compartment, row 0 = hinge side, character 0 = left side:
         grid_mask = ["AABB", "CDDB"]     -> 4 compartments, compartment B is L-shaped

     Dividers are only in the base (they make no sense in the lid).
     Lower walls: comp_h = 15 (0 = full part height).

     THE FILE IS SET UP AS AN EXAMPLE: a symmetrical 3 x 3 grid.
     A box without compartments = compartments = "none".
   ----------------------------------------------------------------------------
   LID POCKET -- a separate part to be glued in (enabled: have_lid_pocket)

     A flat slip-in pocket: plate + side walls on three sides, the fourth
     side is the mouth with a stop rib. It is glued by its side walls onto the
     inner face of the lid, so a slot stays between the pocket plate and the
     lid, pocket_gap high -- cables, documents and the like slide into it.

       pocket_gap      clear height of the slot; 0 = the maximum possible (12.45 mm)
                       = lid_h - pocket_plate_t - pocket_edge_gap
       layout_pocket   false = the pocket is left out of the common layout
                       (use it when your build plate is smaller)
       pocket_plate_t  plate thickness (1.6 mm)
       pocket_wall_t   side wall thickness (2 mm)
       pocket_play     clearance against the lid walls (0.2 mm per side)
       pocket_open     which side it is loaded from [x+:x-:y+:y-]
       pocket_rib      stop rib in the mouth so the contents do not fall out (1.5 mm)

     PRINT:  mode = "pocket" -- the pocket goes onto the plate plate-down, side
            walls and stop rib grow upwards, hence no supports.
     ASSEMBLY: a bead of glue or double-sided tape on the top edges of the side
            walls, press onto the inner lid face. The lid walls set the position.

     NOTE on the view: from the front the pocket looks like an orange plate on the lid --
     the slot is hidden behind it and only shows from the side, from the mouth side.

     Each pocket is a rectangle in ratios 0..1 of the inner footprint:
         [x0, y0, x1, y1]     0,0 = rear left corner (at the hinge), 1,1 = front right
       one pocket over 60 % of the width from the left side:  [[0, 0, 0.6, 1]]
       two pockets of 25 % at both sides:                     [[0, 0, 0.25, 1], [0.75, 0, 1, 1]]
       a 60 % wide pocket in the middle:                      [[0.2, 0, 0.8, 1]]
       a pocket across the full width, half depth:             [[0, 0, 1, 0.5]]

     The pocket is trimmed by the lid cavity, so it can go right to the wall and in
     the corners it takes over the rounding. The collar is therefore drawn only on
     free edges -- where there is a lid wall there is no collar.

     The pocket holds its contents while the lid is open (at 120 degrees the inner
     lid face points up). A closed box has its pockets upside down, so the contents
     rest on whatever is in the base -- that is the nature of any lid pocket.

     NOTE on the view: the pocket is on the INNER side of the lid. The default
     preview camera looks at the back of the lid, so you will not see it. Rotate the
     model (or use the camera 0,0,30,55,0,205,700), or look from above
     in mode = "print", where the lid lies plate-down and the pocket opens upwards.
   ----------------------------------------------------------------------------
   HOW THE CODE IS ORGANISED (for review)

     1    user parameters             -- the only place you normally change
     2    derived values + asserts    -- do not edit, input checks only
     2b   compartment layout           -- pure functions, no geometry
     3    building blocks              -- rounded_layer()
     4    box body                     -- shell, cavity, rib, clips, dividers
     5    separate parts               -- panel, clip, trowel
     6    assembly / layout            -- what goes where in preview and on the plate
     7    mode switch
   ----------------------------------------------------------------------------
   TPU SEALING (optional, have_gasket)

     The groove and rib are designed for plastic on plastic -- the rib in the lid
     enters the groove in the base and the joint seals by contact. When better water
     resistance is needed, a soft TPU cord is put into the groove and the rib compresses it.

       have_gasket     true = build the cord as a separate part
       gasket_squish   compression by the rib (0.25 = 25 %); TPU 95A takes 20-30 %
       gasket_play     clearance to the groove walls; 0 = press fit (the cord holds itself)
       gasket_chamfer  chamfer of the top edge, 45 degrees

     The dimensions are not entered -- they derive from the groove and rib (see section 1):
     height from the compression, width from the groove width at the bottom. With the
     default settings the cord comes out 1.85 mm wide and 2.33 mm high.

     PRINT: flat, lying on the build plate, no supports. Recommended infill
     100 %, 4-5 perimeters, no supports. The cord is not part of the common
     layout (mode = "print") -- print it separately through
     mode = "part", part_name = "gasket".

     The cord is in the assembly preview, sitting in the base groove. In the preview
     the lid is open, so nothing collides; at open_angle = 0 the cord is compressed
     and visually overlaps the rib -- that is physics, not a bug.
   ----------------------------------------------------------------------------
   LID LABEL (parameter lid_label_text)

     An optional engraved label on the OUTER face of the lid -- "what is in the box".
     Inside it would be covered by the pocket; outside you read it on a closed box.

       lid_label_text    text; empty = no label
       lid_label_depth   engraving depth (0.8 mm = 4 layers)
       lid_label_size    0 = automatic (inner_x/16)
       lid_label_pos     offset from the lid centre
       lid_label_flip    the text is cut into the bottom face, so it is rotated
                         by 180 degrees; if it comes out reversed, set false

     PRINT: the outer lid face lies on the build plate, so the label prints
     in the first four layers. To get the label in another colour, swap the
     filament after layer 4.
     NOTE: it needs a font that is on the system. When it is missing OpenSCAD prints
     "Can't get font" and the label is not generated. How to check and fix it is
     in the changelog, section FONT FOR THE LABEL (fontconfig cache, OPENSCAD_FONT_PATH).
   ----------------------------------------------------------------------------
   PREVIEW COLOURS (parameter show_colors; no effect on geometry or export)

     base                     sand      col_base
     dividers in the base     brown     col_div
     lid                      blue-grey col_lid
     pocket collar            orange    col_pocket   <- marks the pocket outline
     seal rib on the lid      green     col_rib
     clips                    brick     col_clip
     front panel              grey      col_panel

     The pocket is orange (col_pocket) -- walls and collar. The default preview
     camera looks at the back of the lid, so you will not see it; rotate the model
     (or uncomment $vpr in section 7) and look into the lid.
   ----------------------------------------------------------------------------
   COORDINATE SYSTEMS (the most common source of confusion in review)

     Parts body(h, lid):   z = 0 is the OUTER face, the cavity starts at z = wall.
                          On the base z = 0 is the outer bottom, on the lid the outer
                          top face -- that is why the lid is only flipped when
                          closing (mirror Z) and nothing is recomputed.
                          Origin = centre of the footprint, hinge at -Y, clips at +Y.

     Clip clip():         drawn in CLOSED-assembly coordinates because it holds
                          both halves at once. For printing it is rotated separately
                          (clip_printable()).

     Print print_layout(): every part separate, Z = 0 on the build plate.
   ----------------------------------------------------------------------------
   COMMENTS: every significant module has a header "what it does / inputs / coordinates".
   Non-trivial numbers say where they come from -- so they can be traced.
   ============================================================================ */


// ============================================================================
// 1. USER PARAMETERS  (everything in mm)
// ============================================================================

/* [1 Box dimensions] */
// Note: outer dimension = inner + 4*wall (on each side two wall thicknesses
// -- cavity, taper and outer shell). Default 210x115 => 224x129 mm.

// Inner width of the box (mm)
inner_x     = 210;
// Inner depth of the box (mm)
inner_y     = 115;
// Wall thickness (mm); 2.4 - 5 mm, below 2.4 the wall prints badly
wall        = 3.5;   // [2.4:0.1:6]
// Inner height of the base (mm); must be more than 7*wall for the screw bosses
base_h      = 33;    // [10:0.5:200]
// Lid height (mm); must be more than 4*wall. It used to be derived as
// 4.1*wall, now it is given in mm -- changing wall does not affect it.
lid_h       = 14.35; // [8:0.5:60]

/* [2 Bolt and clips] */
// The clips hold the lid; their dimensions derive from the bolt length and
// diameter you have at hand (nothing else is configured).

// Length of the M3 bolt you have -- sets the length of the channel in the clip
bolt_len    = 30;    // [10:1:80]
// M3 thread diameter (mm); must be smaller than wall, otherwise the clip cannot pass through the wall
bolt_d      = 3;     // [2:0.5:5]
// Gap between adjacent screw blocks on the wall (mm)
clip_sup_gap = 0.3;  // [0:0.1:2]
// Clips on both sides (true) or only on the front (false)
two_sided   = false;

/* [3 Tolerances] */
// The clearances decide how easily the box closes and how snugly the panel sits.
// A smaller number = tighter joint, but a bigger risk that the parts will not assemble.

// Seal rib clearance per side (mm); 0.1 - 0.25
fit_gap     = 0.15;  // [0.05:0.01:0.4]
// General assembly clearance for the panel and the seats (mm)
play        = 0.2;   // [0:0.05:0.6]
// Allowance added to the through hole for the bolt (mm)
hole_clear  = 0.2;   // [0:0.05:0.6]
// Taper of the conical (self-tapping) hole (mm)
hole_taper  = 0.4;   // [0:0.1:1.5]
// Counterbore length for the bolt head (mm)
hole_cs_len = 5;     // [2:0.5:12]

/* [4 Compartments] */
// Dividers are only in the base (in the lid they make no sense).
// The default is an example: a symmetrical 3 x 3 grid, cell 68.67 x 37.0 mm.

// How compartments are given: none = none, sizes = free dimensions, grid = cell count
compartments = "grid";  // [none, sizes, grid]
// Divider thickness (mm); below 1.2 mm it does not print reliably
div_t        = 2.0;     // [1.2:0.1:5]
// Divider overlap into the wall and floor (mm) -- a joint without a gap
div_overlap  = 0.3;     // [0:0.1:1]
// Divider ends below the rim (mm) so the lid does not touch it
div_top_clear = 0.2;    // [0:0.1:2]
// Divider height (mm); 0 = full height of the part
comp_h       = 0;       // [0:1:200]

// Mode sizes: column widths left to right (mm); empty [] = one column
comp_x     = [60, 60];
// Mode sizes: row depths from the hinge wall (mm); empty [] = one row
comp_y     = [];
// Mode sizes: what to do with the leftover space -- last = last, scale = proportional, equal = equal
comp_fill  = "last";    // [last, scale, equal]

// Mode grid: number of columns
grid_cols  = 3;         // [1:1:10]
// Mode grid: number of rows (row 0 is at the hinge)
grid_rows  = 3;         // [1:1:10]
// Merging cells: rows as text, the same character = the same compartment.
// Empty [] = every cell separate. Example: ["AAB", "CDB"] = 3 columns,
// 2 rows, 4 compartments, compartment B is L-shaped.
grid_mask  = [];

/* [5 Lid pocket] */
// Flat pocket for cables or documents: a plate + side walls on three
// sides, glued onto the inner face of the lid. It is a separate part -- as
// part of the lid the plate would be a 120 mm bridge and would only print with supports.

// Build the pocket (a separate part to be glued in)
have_lid_pocket = true;
// Pockets as rectangles in ratios 0..1 of the inner footprint: [x0, y0, x1, y1].
// 0,0 = rear left corner (at the hinge), 1,1 = front right. Example of one
// pocket over 60 % of the width: [[0, 0, 0.6, 1]]. The list cannot be edited in the Customizer.
lid_pockets   = [[0, 0, 0.6, 1]];
// Clear height of the slot (mm); 0 = the maximum possible (from the lid depth)
pocket_gap    = 0;      // [0:0.5:30]
// What to leave between the pocket plate and the lid rim (mm)
pocket_edge_gap = 0.3;  // [0.1:0.05:2]
// Pocket plate thickness (mm)
pocket_plate_t = 1.6;   // [1.2:0.2:4]
// Pocket side wall thickness (mm)
pocket_wall_t = 2.0;    // [1.2:0.2:5]
// Clearance against the lid walls per side (mm)
pocket_play   = 0.2;    // [0:0.05:1]
// From which side the pocket is loaded: x+ = towards the right edge
pocket_open   = "x+";   // [x+, x-, y+, y-]
// Stop rib in the mouth so the contents do not fall out (mm); 0 = no rib
pocket_rib    = 1.5;    // [0:0.5:5]
// Pocket corner radius (mm)
pocket_r      = 6;      // [0:1:20]

/* [6 TPU gasket] */
// The groove and rib seal plastic against plastic. For better water resistance
// a TPU cord can be put into the groove and the rib compresses it. The cord
// dimensions derive from the groove and the rib, they are not entered -- only squish and clearance change.

// Build the TPU gasket (a separate part; visible in the groove in the preview)
have_gasket    = true;
// Cord compression by the rib when closed; 0.25 = 25 %, TPU 95A takes 20-30 %
gasket_squish  = 0.25;  // [0.1:0.01:0.4]
// Clearance to the groove walls per side (mm); 0 = press fit, the cord holds by itself
gasket_play    = 0.1;   // [0:0.05:0.4]
// Chamfer of the cord top edge, 45 degrees (mm)
gasket_chamfer = 0.4;   // [0.1:0.1:1.2]

/* [7 Lid label] */
// Engraved into the OUTER face of the lid, so it is readable on a closed box.
// Inside it would be covered by the pocket. Empty text = no label.
// If the label does not appear, the font is missing -- the console says "Can't get font".

// What is in the box; "" = no label
lid_label_text   = "Testovací název";
// Font size (mm); 0 = automatic (inner_x/16)
lid_label_size   = 0;    // [0:1:60]
// Engraving depth into the outer face of the lid (mm)
lid_label_depth  = 0.8;  // [0.2:0.1:3]
// Label offset from the lid centre in mm: [x, y]
lid_label_pos    = [0, 0];
// Rotate the label by 180 degrees (the text is cut into the bottom face of the lid);
// true = correctly readable on a closed box
lid_label_flip   = true;

/* [8 Panel and base caption] */
// The panel is a laser-cut or printed front plate screwed onto the screw
// bosses inside the base or the lid. Without a panel enabled the dxf mode trips an assert.

// Panel thickness (mm)
panel_t          = 2;    // [1:0.1:6]
// Top face of the screw bosses below the base rim (mm)
panel_inset_base = 2;    // [0.5:0.5:20]
// The same for the lid (mm)
panel_inset_lid  = 2;    // [0.5:0.5:20]
// Panel bolt diameter (mm)
panel_screw_d    = 3;    // [2:0.5:5]
// The base has screw bosses for a panel
have_panel_base  = false;
// The lid has screw bosses for a panel
have_panel_lid   = false;

// Engrave the dimensions on the inside of the base ("224x129x54.35 | 3.5 mm")
engrave        = false;
// Engraving depth of the caption (mm)
engrave_depth  = 0.6;    // [0.2:0.1:2]
// Caption font size (mm); 0 = automatic
label_size     = 0;      // [0:1:60]
// Caption font; must be a family OpenSCAD can see (Help -> Font List)
label_font     = "Tahoma:style=Bold";
// Caption text; "" = automatic from the dimensions
label_text     = "";

/* [9 View and colours] */
// Colours only affect the preview, they never reach the STL or the DXF.

// What gets rendered (see the file header)
mode        = "preview";  // [preview, print, pocket, part, dxf]
// Which part for mode = "part"
part_name   = "base";     // [base, lid, clip, pocket, trowel, gasket]
// Lid opening angle in the preview (degrees)
open_angle  = 120;        // [0:1:150]
// Gap between parts when printing (mm)
layout_gap  = 6;          // [2:0.5:30]
// Put the pocket into the common layout (false = print it separately in mode = "pocket")
layout_pocket = true;
// Arc smoothness; 1.2 matches the original model ($fn = 60)
fn_scale    = 1.2;        // [0.6:0.05:2]
// Colour the parts in the preview
show_colors = true;
// Base colour
col_base    = "#D8C48A";
// Lid colour
col_lid     = "#8FA9BF";
// Divider colour
col_div     = "#A9713A";
// Pocket colour
col_pocket  = "#E0762E";
// Seal rib colour
col_rib     = "#6E9B5A";
// Clip colour
col_clip    = "#B23A2E";
// Panel colour
col_panel   = "#8A8A8A";
// TPU gasket colour
col_gasket  = "#111111";
// TPU insert colour
col_insert  = "#2B2B33";

/* [10 Insert for compartments] */
// Optional TPU insert for one grid cell: a plate with a matrix of holes the
// items are pressed into and held by friction. The hole is deliberately
// smaller than the item -- by insert_grip. It is computed for a cell, not for
// a merged compartment. Example: adapters between RF connectors (BNC, N, SMA).

// Build the insert (a separate part; visible in the cell in the preview)
have_insert   = false;
// Cell the insert belongs to: [column, row] from the left hinge corner
insert_cell   = [0, 0];
// Insert thickness (mm); must be less than the inner height of the base
insert_t      = 12;    // [4:0.5:40]
// Thickness of the hole floors (mm); 0 = through holes
insert_floor_t = 1.6;  // [0:0.2:6]
// Diameter of the item the hole is for (mm)
insert_item_d = 14.5;  // [3:0.5:60]
// How much smaller the hole is than the item (mm on diameter) -- this grips
insert_grip   = 0.4;   // [0:0.1:2]
// Wall between holes (mm)
insert_wall_t = 1.6;   // [0.8:0.2:6]
// Play against the cell walls on each side (mm)
insert_play   = 0.3;   // [0:0.05:1.5]
// Hole pitch (mm); 0 = hole diameter + wall
insert_pitch  = 0;     // [0:0.5:80]
// Corner radius of the insert (mm)
insert_r      = 3;     // [0:0.5:15]
// Number of holes; 0 = as many as fit into the cell
insert_cols   = 0;     // [0:1:20]
insert_rows   = 0;     // [0:1:20]

/* [Hidden] */
// Derived values -- hidden in the Customizer, they change with the parameters above.

// length of the channel in the clip and width of the screw block
clip_w      = bolt_len/2 - 0.6;
clip_sup_w  = bolt_len/4;

// 2. DERIVED VALUES AND CHECKS  -- do not edit
// ============================================================================

outer_x  = inner_x + 4*wall;                       // 224.0
outer_y  = inner_y + 4*wall;                       // 129.0
outer_h  = (wall + base_h) + (wall + lid_h);       // 54.35 closed box
// The gasket parameters are in section 1 (group 6); here only the cord dimensions
// are derived, from the groove and the rib.

// Features added to the shell must not end exactly on its surface.
// Coplanar contact creates edges with four faces in the mesh -- trimesh
// reports them as "not watertight" and it is a real defect, not an
// artefact. 0.2 mm inset is invisible in print and the joint stays
// continuous (the feature still reaches into the wall).
skin_inset = 0.2;

rib_h    = 0.5*wall;                               // seal rib height
groove_h = wall + 0.1;                             // groove depth (0.1 above the rim)
n_clips  = two_sided ? 4 : 2;

// The cord dimensions are not estimated but derived from the groove and the rib.
//   gasket_space  free vertical space between the groove bottom and the rib tip;
//                 0.1 is subtracted because the groove stands 0.1 mm above the rim
//   gasket_h      cord height so that the rib compresses it by gasket_squish
//   gasket_w      groove width at its narrowest point (at the bottom) minus clearance
gasket_space = groove_h - 0.1 - rib_h;
gasket_h     = gasket_space/(1 - gasket_squish);
gasket_out_d = 6.5*wall + 2*fit_gap - 2*gasket_play;
gasket_in_d  = 5.5*wall - 2*fit_gap + 2*gasket_play;
gasket_w     = (gasket_out_d - gasket_in_d)/2;
// gasket footprint around the centre -- the outer groove outline (6.5*wall) enlarged
// by half the outer diameter; used by the build plate layout
gasket_half_x = inner_x/2 - 2*wall + gasket_out_d/2;
gasket_half_y = inner_y/2 - 2*wall + gasket_out_d/2;

// font size of the lid label (0 = automatic)
lid_label_size_eff = lid_label_size == 0 ? inner_x/16 : lid_label_size;

// Clear height of the slot: 0 = as much as fits into the lid.
// The inner depth of the lid is the whole lid_h -- the cavity runs from the inner face
// (z = wall) up to the rim (z = wall + lid_h), so above the inner face
// exactly lid_h is available. Only the pocket plate and a reserve are subtracted.
pocket_gap_eff = pocket_gap > 0
               ? pocket_gap
               : lid_h - pocket_plate_t - pocket_edge_gap;

// Input checks. On violation OpenSCAD stops the render with a message --
// the model does not break "silently" (the original version quietly produced
// empty output or bodies below the build plate for bad inputs).
assert(inner_x > 10*wall,  "inner_x is too small with respect to wall");
assert(inner_y > 10*wall,  "inner_y is too small with respect to wall");
assert(base_h  > 7*wall,   "base_h must be > 7*wall (groove + screw blocks)");
assert(lid_h   > 4*wall,   "lid_h must be > 4*wall (3 shell layers + rib)");
// below 6.1*wall clip_support uses a substitute seeding plate at the floor
// valid part_name values (for mode = "part"); search() on a vector of strings
// behaves like a numeric lookup in this version, hence a plain comparison
function valid_part(n) =
    n == "base" || n == "lid" || n == "clip" || n == "pocket" ||
    n == "trowel" || n == "gasket" || n == "insert";

assert(bolt_d  < wall,     "bolt_d must be smaller than wall (otherwise the clip cannot pass through the wall)");
assert(clip_sup_w > 2*wall, "clip_sup_w is too narrow, reduce the bolt diameter");
assert(fit_gap >= 0 && fit_gap < 0.6, "fit_gap outside the sensible range 0 - 0.6 mm");
assert(!have_panel_lid  || (lid_h  - panel_inset_lid  > 3.5*wall),
       "the panel does not fit into the lid: lower panel_inset_lid or raise lid_h");
assert(!have_panel_base || (base_h - panel_inset_base > 3.5*wall),
       "the panel does not fit into the base: lower panel_inset_base or raise base_h");
assert(mode != "dxf" || have_panel_base || have_panel_lid,
       "for mode=\"dxf\" enable have_panel_base or have_panel_lid");
assert(mode != "part" || valid_part(part_name),
       "part_name must be base, lid, clip, pocket or trowel");
assert(!(mode == "part" && part_name == "pocket") || have_lid_pocket,
       "part_name = \"pocket\", but have_lid_pocket is false");
assert(!have_insert || compartments != "none",
       "the insert needs compartments: compartments must be \"grid\" or \"sizes\"");
assert(!have_insert || insert_t < base_h,
       "the insert is taller than the inner height of the base: insert_t < base_h");
assert(!have_insert || ins_hole > 2,
       "the insert hole came out below 2 mm -- reduce insert_grip");
assert(!have_insert || ins_w > 8 && ins_d > 8,
       "the cell is too small for an insert (less than 8 mm after play)");
assert(gasket_squish >= 0.10 && gasket_squish <= 0.40,
       "gasket_squish outside the sensible range 0.10 - 0.40");
assert(gasket_w >= 1.2,
       "the cord would be thinner than 1.2 mm -- reduce gasket_play");
assert(gasket_chamfer > 0 && gasket_chamfer < gasket_w/2,
       "gasket_chamfer must be between 0 and half the cord width");
assert(!(mode == "part" && part_name == "gasket") || have_gasket,
       "part_name = \"gasket\", but have_gasket is false");
assert(!(mode == "part" && part_name == "insert") || have_insert,
       "part_name = \"insert\", but have_insert is false");


// adaptive arc resolution: small holes do not need 60 segments,
// a large cone needs more of them than a small cylinder
function fn_for(d) = min(96, max(18, ceil(d * 2 * fn_scale)));


// Colour only for clarity in the preview. It has no effect on geometry or export --
// OpenSCAD uses color() only for drawing, it never reaches the STL/DXF.
module tint(c) {
    if (show_colors) color(c) children(); else children();
}


// ============================================================================
// 2b. COMPARTMENTS -- layout computation
// ============================================================================
// Both modes ("sizes" and "grid") convert to the same cell grid, so there is
// only one geometry and the modes can even be combined (exact widths + mask).
//
//   comp_sx[i]       width of cell i in X (dividers excluded), left to right
//   comp_sy[j]       depth of cell j in Y, from the hinge (-Y) to the front wall
//   comp_starts_*    left / rear edge of the cell relative to the inner wall
//   comp_grid[j][i]  character = which compartment the cell belongs to (same = joined)
//
// Invariant: sum of cells + (n-1) dividers = inner dimension. That is handled
// by fit_sizes() for "sizes" and by a direct formula for "grid".

function sum_v(v, i = 0) = i >= len(v) ? 0 : v[i] + sum_v(v, i + 1);
function min_v(v, i = 0, m = 1e9) = i >= len(v) ? m : min_v(v, i + 1, min(m, v[i]));

// fill the widths up so that together with the dividers they exactly span "span"
function fit_sizes(sz, span, t, fill) =
    len(sz) == 0 ? [span] :
    let(free = span - (len(sz) - 1) * t,
        rest = free - sum_v(sz))
        fill == "scale" ? [for (s = sz) s * free / sum_v(sz)]
      : fill == "equal" ? [for (s = sz) s + rest / len(sz)]
      : [for (i = [0 : len(sz) - 1]) i == len(sz) - 1 ? sz[i] + rest : sz[i]];

// cell origins (relative to the inner wall)
function starts(sz, t, i = 0, acc = 0) =
    i >= len(sz) ? [] : concat([acc], starts(sz, t, i + 1, acc + sz[i] + t));

function chars(s, i = 0) = i >= len(s) ? [] : concat([s[i]], chars(s, i + 1));

// mask "every cell separate"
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

assert(div_t >= 1.2, "div_t must be >= 1.2 mm (3 perimeters with a 0.4 nozzle)");
assert(compartments != "sizes" || (sum_v(comp_x) == 0 || sum_v(comp_x) + (n_comp_x-1)*div_t <= inner_x + 0.01),
       "the sum of comp_x + dividers is larger than inner_x");
assert(compartments != "sizes" || (sum_v(comp_y) == 0 || sum_v(comp_y) + (n_comp_y-1)*div_t <= inner_y + 0.01),
       "the sum of comp_y + dividers is larger than inner_y");
assert(len(grid_mask) == 0 || (len(grid_mask) == n_comp_y && len(grid_mask[0]) == n_comp_x),
       "grid_mask must have n_comp_y rows of n_comp_x characters");
// --- TPU insert: dimensions derived from the cell it belongs to -------------
ins_col  = min(insert_cell[0], n_comp_x - 1);
ins_row  = min(insert_cell[1], n_comp_y - 1);
ins_w    = comp_sx[ins_col] - 2*insert_play;
ins_d    = comp_sy[ins_row] - 2*insert_play;
ins_hole = insert_item_d - insert_grip;              // the hole is smaller than the item
ins_pitch = insert_pitch > 0 ? insert_pitch : ins_hole + 2*insert_wall_t;
// The cavity corner is rounded, so an insert in a corner cell needs at least
// that radius -- otherwise its corner pushes into the wall. Inner cells have
// square corners and the rounding does not hurt.
ins_corner_r = (5.5*wall - 2*fit_gap)/2;
ins_r_eff    = max(insert_r, ins_corner_r + insert_play);

// how many holes fit: n holes take n*diameter + (n-1)*wall, hence +wall up top
ins_cols = insert_cols > 0 ? insert_cols : max(1, floor((ins_w + insert_wall_t)/ins_pitch));
ins_rows = insert_rows > 0 ? insert_rows : max(1, floor((ins_d + insert_wall_t)/ins_pitch));
assert(compartments == "none" || min_v(comp_sx) > 4*div_t, "some compartment is too narrow in width");
assert(compartments == "none" || min_v(comp_sy) > 4*div_t, "some compartment is too narrow in depth");
assert(lid_label_depth <= wall - 1.2,
       "the lid label is deeper than the lid plate: lid_label_depth <= wall - 1.2");
// Width of the label text. In newer versions textmetrics() returns an object with
// (size, advance), in older ones an array [width, height, ...] -- hence both paths.
// If the font cannot be loaded it returns undef and the check is skipped.
function label_width(t, s, f) =
    let(m = textmetrics(t, size = s, font = f))
        is_undef(m)        ? undef
      : is_undef(m[0])     ? m.size[0]     // newer: object
      :                      m[0];         // older: array

assert(lid_label_text == ""
       || label_width(lid_label_text, lid_label_size_eff, label_font) == undef
       || label_width(lid_label_text, lid_label_size_eff, label_font) <= outer_x - 2*wall,
       "the lid label does not fit on the lid face: reduce lid_label_size or shorten the text");
assert(!have_lid_pocket || pocket_gap_eff + pocket_plate_t <= lid_h + 0.01,
       "the pocket is taller than the inside of the lid: pocket_gap + pocket_plate_t <= lid_h");
assert(!have_lid_pocket || pocket_play < pocket_wall_t,
       "pocket_play must be smaller than the side wall thickness");
// every pocket: ratios within 0..1 and after the side walls are subtracted a usable slot is left
if (have_lid_pocket) for (p = lid_pockets)
    assert(p[0] >= 0 && p[1] >= 0 && p[2] <= 1 && p[3] <= 1
           && (p[2] - p[0]) * inner_x > 4*pocket_wall_t + 10
           && (p[3] - p[1]) * inner_y > 4*pocket_wall_t + 10,
           "the pocket must be [x0,y0,x1,y1] within 0..1 and large enough for a slot");
assert(comp_h == 0 || comp_h <= base_h, "comp_h is larger than the inner height of the base");


// ============================================================================
// 3. BASIC BUILDING BLOCKS
// ============================================================================

// ---------------------------------------------------------------------------
// rounded_layer(w, d, d1, d2, h, corner_inset) -- rounded block, the basis of everything
//   Convex hull of four cones = the same as the original module layer() did.
//
//   w, d         outline; the corner circles are corner_inset from the edge, so
//                with d = 4*wall and corner_inset = 2*wall the outer dimension
//                comes out exactly w x d -- that is why both are tied to wall
//   d1 -> d2     diameter at z = 0 and at z = h:
//                  d1 == d2  vertical wall
//                  d2 > d1   chamfer / widening (slope = atan((d2-d1)/2/h))
//                  d2 < d1   converging (seal rib, inner groove)
//   h            height of the layer
// ---------------------------------------------------------------------------
module rounded_layer(w, d, d1, d2, h, corner_inset = 2*wall) {
    hull() for (sx = [-1,1], sy = [-1,1])
        translate([sx*(w/2 - corner_inset), sy*(d/2 - corner_inset), 0])
            cylinder(h = h, d1 = d1, d2 = d2, $fn = fn_for(max(d1, d2)));
}


// ============================================================================
// 4. BOX BODY
// ============================================================================

// ---------------------------------------------------------------------------
// shell(h) -- outer envelope of the part, four layers on top of each other
//   h : part height (base_h for the base, lid_h for the lid)
//
//   From the bottom: chamfer 4W -> 6W  (height 1W)
//             vertical wall 6W    (height h - 3W)
//             transition 6W -> 8W (height 1W)
//             top rim 8W          (height 2W)
//   This widens the wall from 3.5 to 7 mm, the transition slope is ~14 degrees --
//   printable without supports and it keeps the "rugged" look.
//   The cavity is cut into the envelope only in body(); here it is a solid block.
// ---------------------------------------------------------------------------
module shell(h) {
    translate([0, 0, 0])            rounded_layer(inner_x, inner_y, 4*wall, 6*wall, wall);
    translate([0, 0, wall])         rounded_layer(inner_x, inner_y, 6*wall, 6*wall, h - 3*wall);
    translate([0, 0, wall + h - 3*wall]) rounded_layer(inner_x, inner_y, 6*wall, 8*wall, wall);
    translate([0, 0, wall + h - 2*wall]) rounded_layer(inner_x, inner_y, 8*wall, 8*wall, 2*wall);
}

// ---------------------------------------------------------------------------
// clip_ribs(h) -- two longitudinal ribs on the side walls
//   Slabs at y = ±0.25*inner_y across the full width. After the cavity is cut,
//   bosses remain at the edges that straighten the conical wall into a vertical
//   one (keeps the "rugged" edge look and stiffens the wall near the clips).
//   Outer dimension inner_x + 4W = the same as the top rim, so the rib is
//   flush with the rim and does not stick out.
// ---------------------------------------------------------------------------
module clip_ribs(h) {
    for (sy = [-1,1]) hull() {
        translate([0, sy*0.25*inner_y, wall + h/2]) cube([inner_x + 4*wall - 2*skin_inset, 2*wall, h], center = true);
        translate([0, sy*0.25*inner_y, wall/2])     cube([inner_x + 2*wall - 2*skin_inset, 2*wall, wall], center = true);
    }
}

// ---------------------------------------------------------------------------
// cavity(h) -- inner cavity, subtracted from the envelope
//   It starts at z = wall (floor thickness) and runs h+1 past the rim so the cut
//   goes through the whole wall and no membrane is left.
//   Profile 4W with corner_inset 2W = exactly inner_x x inner_y, R = 2*wall,
//   with VERTICAL walls. The whole compartment computation rests on that -- if the
//   cavity were ever made conical, the dividers would have to be trimmed in 3D.
// ---------------------------------------------------------------------------
module cavity(h) {
    translate([0, 0, wall]) rounded_layer(inner_x, inner_y, 4*wall, 4*wall, h + 1);
}

// ---------------------------------------------------------------------------
// interior_2d(delta) -- cavity footprint as a 2D outline
//   The same shape cavity() cuts, only in 2D. Because the cavity walls are
//   vertical, the dividers can be computed entirely here and just extruded -- no
//   trimming against a 3D cavity.
//   delta > 0 enlarges the outline; used for the divider overlap into the wall so the joint
//   is continuous and no tangent (coplanar) face appears.
// ---------------------------------------------------------------------------
module interior_2d(delta = 0) {
    offset(delta = delta)
        hull() for (sx = [-1,1], sy = [-1,1])
            translate([sx*(inner_x/2 - 2*wall), sy*(inner_y/2 - 2*wall)])
                circle(d = 4*wall, $fn = fn_for(4*wall));
}

// ---------------------------------------------------------------------------
// divider_2d() -- footprint of all dividers
//   Single rule: a divider runs where neighbouring cells have a DIFFERENT character
//   in comp_grid. That automatically yields the merged (L-shaped) compartments and
//   nothing else needs computing.
//
//   Vertical divider between cells (i, j) and (i+1, j):
//     the divider sits on the cell boundary, its centre = end of cell i + div_t/2
//   Horizontal divider between (i, j) and (i, j+1): the same, only along Y
//
//   Overlaps: div_t sideways   -> joint with the perpendicular divider
//             div_overlap      -> joint with the wall (only in compartment_walls)
//   Without overlaps the slabs would only touch and CGAL would produce a tangent face.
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
// compartment_walls(h) -- dividers extruded to height
//   h      : height of the part the dividers belong to (base or lid)
//   Position: starts div_overlap BELOW the floor (joint with the floor) and ends
//            div_top_clear BELOW the rim so the lid does not touch the dividers
//            and no coplanar face with the rim appears.
//   IMPORTANT: it is called in body() AFTER difference(), otherwise the cavity would
//   erase the dividers at once (they are inside the cavity).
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
// seal_groove(h) -- groove for the seal rib, cut into the base rim
//   The 6.5W/7W and 5.5W/5W profiles lie 2W from the wall, so the groove is entirely inside
//   the rim thickness and never reaches the cavity (which ends at the 4W profile).
//   Groove width = (outer diameter - inner)/2: 1.75 mm at the bottom, 3.5 mm at the rim
//   -- it is a trapezoid that takes an identically shaped rib.
//   fit_gap moves both flanks apart so the rib fits without friction.
//
//   NOTE the code form: it subtracts a RING (A - B) in a single difference(),
//   not A and B separately. Subtracting B as well would remove the inner rim lip
//   (~1.75 x 3.6 mm around the whole perimeter = 5 400 mm3).
// ---------------------------------------------------------------------------
module seal_groove(h) {
    translate([0, 0, wall + h - wall])
        difference() {
            rounded_layer(inner_x, inner_y, 6.5*wall + 2*fit_gap, 7*wall + 2*fit_gap, groove_h);
            rounded_layer(inner_x, inner_y, 5.5*wall - 2*fit_gap, 5*wall - 2*fit_gap, groove_h);
        }
}

// ---------------------------------------------------------------------------
// seal_rib() -- seal rib on the lid
//   Same profile as the groove but without fit_gap (the rib stays nominal).
//   It is added as a separate body OUTSIDE the difference() in body(), otherwise
//   the cavity would erase it. It sinks 0.2 mm into the lid so the joint is continuous
//   and no coplanar face with the outer lid face appears.
//
//   Geometry: the rib is 1.75 mm high in a 3.6 mm deep groove, so
//   it does not reach the groove bottom -- it seals on the flanks, not on the face.
module seal_rib() {
    // the rib sinks 0.2 mm into the lid: continuous joint, no coplanar face
    translate([0, 0, wall + lid_h - 0.2])
        difference() {
            rounded_layer(inner_x, inner_y, 7*wall, 6.5*wall, rib_h + 0.2);
            translate([0, 0, -0.05]) rounded_layer(inner_x, inner_y, 5*wall, 5.5*wall, rib_h + 0.25);
        }
}

// TPU gasket cord for the base groove (have_gasket). A separate part: it prints
// flat, so it needs no supports, and it is simply laid into the groove.
// The footprint copies the groove at its narrowest point (at the bottom), reduced by
// the clearance, so higher up the cord always fits into the widening profile.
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

// The gasket in its working position: in the base, resting on the groove bottom.
// Used by the tests (tests/gasket-fit.scad), which verify that the rubber
// fits and that the rib compresses it. Deliberately not part of the assembly preview.
// TPU insert for a compartment: a plate with a matrix of holes the items are
// pressed into. The hole is smaller than the item by insert_grip, so the TPU
// grips it -- that is the whole principle, no latches or lids.
// It prints flat, holes up, without supports.
module insert() {
    difference() {
        // body: the cell footprint reduced by the play, with rounded corners
        linear_extrude(height = insert_t, convexity = 4)
            offset(r = ins_r_eff) offset(delta = -ins_r_eff)
                square([ins_w, ins_d], center = true);

        // holes: a grid centred on the plate, the floor keeps insert_floor_t
        for (j = [0 : ins_rows - 1], i = [0 : ins_cols - 1])
            translate([(i - (ins_cols - 1)/2)*ins_pitch,
                       (j - (ins_rows - 1)/2)*ins_pitch,
                       insert_floor_t])
                cylinder(h = insert_t - insert_floor_t + 0.1,
                         d = ins_hole, $fn = fn_for(ins_hole));
    }
}

// The insert in its working position: in the chosen cell, resting on the
// cavity floor. Used by the preview and by the fit test.
module insert_in_cell() {
    // 0.01 mm above the cavity floor: otherwise it lies face on face and
    // boolean ops make "hairline" edges out of it (same as the gasket).
    translate([-inner_x/2 + comp_starts_x[ins_col] + comp_sx[ins_col]/2,
               -inner_y/2 + comp_starts_y[ins_row] + comp_sy[ins_row]/2,
               wall + 0.01])
        insert();
}

module gasket_in_groove() {
    // 0.01 mm above the groove bottom: otherwise the rubber would lie exactly on the
    // bottom, face on face. Coplanar faces decide boolean operations
    // "by a hair" -- they changed the component count with input rounding.
    // 0.01 mm shows neither in printing nor in sealing.
    translate([0, 0, base_h + 0.01]) gasket();
}

module gasket() {
    straight_h = gasket_h - gasket_chamfer;

    // lower part with the full cross-section
    linear_extrude(height = straight_h, convexity = 4) gasket_2d();

    // The chamfered top (45 degrees) is built layer by layer. Hull() of two rings
    // would not work: hull is the convex hull of the whole outline, so it would
    // fill the hole in the middle with a slab. The layers overlap by 0.01 mm so the joint
    // is watertight.
    steps = 8;
    for (i = [0 : steps - 1])
        translate([0, 0, straight_h + i*gasket_chamfer/steps])
            linear_extrude(height = gasket_chamfer/steps + 0.01, convexity = 4)
                gasket_2d(gasket_chamfer*(i + 1)/steps);
}

// ---------------------------------------------------------------------------
// lid_label() -- engraved label on the OUTER face of the lid ("what is in the box")
//   In lid coordinates the outer lid face is z = 0 and when printing it lies on
//   the build plate -- so the label prints in the first layers (0.8 mm = 4 layers).
//   The cut runs from z = -0.1 to z = depth, so it only removes material from the surface.
//   From outside the text appears mirrored (you look at the cut from the other side),
//   so it is mirrored in X before extrusion.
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
// rounded_rect_2d(w, d, r) -- rounded rectangle centred at the origin
//   Used for the pocket and its collar; offset(r) rounds the corners of the square.
// ---------------------------------------------------------------------------
module rounded_rect_2d(w, d, r) {
    offset(r = r) square([w - 2*r, d - 2*r], center = true);
}

// Ratio 0..1 -> coordinate in the part (0 = left / rear edge of the cavity)
function pocket_px(f) = -inner_x/2 + f * inner_x;
function pocket_py(f) = -inner_y/2 + f * inner_y;

// ---------------------------------------------------------------------------
// pocket_2d(p) -- footprint of one pocket, trimmed by the lid cavity
//   p = [x0, y0, x1, y1] in ratios 0..1 (see the parameters).
//   Trimming by interior_2d(0) does two things at once:
//     - the pocket may end right at the wall (ratio 0 or 1) and never cut into it,
//       even if you would wish the ratios to say otherwise
//     - in the corners it takes over the cavity rounding, so nothing shows an edge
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
// pocket_shape(p) -- footprint of the finished pocket
//   The pocket outline trimmed by the lid cavity, reduced by pocket_play so the part
//   drops freely into the lid. Trimming by the cavity guarantees the pocket never
//   reaches the lid wall, even when the ratios in lid_pockets are 0 or 1.
// ---------------------------------------------------------------------------
module pocket_shape(p) {
    offset(delta = -pocket_play) pocket_2d(p);
}

// Mouth strips for the individual sides -- the band taken off the side walls
// so that the pocket stays open on one side.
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
// pocket_insert(p) -- the separate pocket part to be glued into the lid
//   Shape: a plate + side walls on three sides, the fourth side open (the mouth),
//   with a stop rib in the mouth. It is put together like this:
//     z = 0                    plate (pocket_plate_t) -- printed on the build plate
//     z = plate_t .. +gap      side walls (pocket_wall_t) -- their top edges
//                              are glued to the inner lid face
//   The slot between the plate and the lid face is pocket_gap high, the contents
//   slide in through the mouth and the stop rib keeps them from falling out.
//   PRINT: plate down, side walls and stop rib grow upwards => no supports.
//   ASSEMBLY: a thin bead of glue (or double-sided tape) on the top edges
//   of the side walls, press onto the inner lid face. The lid walls set the position.
// ---------------------------------------------------------------------------
module pocket_insert(p) {
    // plate
    linear_extrude(height = pocket_plate_t, convexity = 4) pocket_shape(p);
    // side walls on three sides (the fourth = mouth)
    translate([0, 0, pocket_plate_t])
        linear_extrude(height = pocket_gap_eff, convexity = 4)
            difference() {
                difference() {
                    pocket_shape(p);
                    offset(delta = -pocket_wall_t) pocket_shape(p);
                }
                pocket_mouth(p);
            }
    // stop rib in the mouth -- a strip on the plate that narrows the entry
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

// Dimensions of the finished pocket (without clearance) -- for the build plate layout
function pocket_w(p) = pocket_px(p[2]) - pocket_px(p[0]) - 2*pocket_play;
function pocket_d(p) = pocket_py(p[3]) - pocket_py(p[1]) - 2*pocket_play;
// after a 90 degree rotation width and depth swap
function pocket_wpx(p, rot) = (rot == 0 || rot == 180) ? pocket_w(p) : pocket_d(p);
function pocket_hpx(p, rot) = (rot == 0 || rot == 180) ? pocket_d(p) : pocket_w(p);
// origin of the i-th pocket in the layout (they queue up with a layout_gap)
function pocket_dx(i, rot) =
    i <= 0 ? 0
           : pocket_dx(i - 1, rot) + pocket_wpx(lid_pockets[i-1], rot) + layout_gap;

// pocket placed with its rear left corner at the origin (for the layout)
module pocket_part_at(p) {
    translate([-(pocket_px(p[0]) + pocket_play), -(pocket_py(p[1]) + pocket_play), 0])
        tint(col_pocket) pocket_insert(p);
}

// ---------------------------------------------------------------------------
// pocket_layout() -- pocket layout on the build plate
//   The pockets print separately from the lid (mode = "pocket") because they are glued
//   in only after printing. They are placed side by side with a layout_gap.
// ---------------------------------------------------------------------------
module pocket_layout(x0 = 0, rot = 0) {
    for (i = [0 : len(lid_pockets) - 1]) {
        p = lid_pockets[i];
        // after a 90 degree rotation the part lies in x = -d..0, so it is shifted
        // only in the outer translate (a shift inside rotate would be rotated too)
        translate([x0 + pocket_dx(i, rot) + (rot == 90 ? pocket_d(p) : 0),
                   -pocket_hpx(p, rot) / 2, 0])
            rotate([0, 0, rot])
                pocket_part_at(p);
    }
}

// ---------------------------------------------------------------------------
// clip_reliefs(h) -- recesses in the lid for the clip tips
//   On the lid the clip has two lobes (3.5*bolt_d + 2 diameter) that it snaps into.
//   Without the recess the tip would hit the solid lid wall and could not snap in.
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
// hinge_lobe(h) -- hinge lobe on the lid
//   Only with one-sided clips (two_sided == false), otherwise the hinge is replaced
//   by clips on both sides. The lobe has a hole for a bolt that also passes through
//   the hook in the base -- together they form the axis the lid turns about (see swing()).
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
// screw_hole(len, d, pos) -- hole for an M3 bolt
//   len : block length, the hole is 1 mm longer so it goes through on both sides
//   d   : thread diameter, the hole is d + hole_clear (through)
//   pos : cone orientation for a self-tapping bolt:
//           0 = cylindrical through hole
//           1 = narrows towards -X (d1 narrow, d2 wide)
//           2 = narrows towards +X
//   The cone lets the bolt be driven in from one side and cut its own thread
//   at the narrow end -- hence "conical holes for screw without nuts".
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
// clip_support(h, lid, hole_pos) -- screw block on the side wall
//   The clip that holds the lid snaps onto it. It exists on the base and on the lid;
//   they differ only in lobe height, because the lid is lower.
//   lid      : false = base, true = lid
//   hole_pos : orientation of the conical bolt hole (see screw_hole)
//
//   Local variables (derived from h so they fit both the base and the lid):
//     z_out    height of the upper lobe         = h - 1.5W above the floor
//     z_in     height of the lower lobe (hole)  = h - 3W (base) / h - 3.5W (lid)
//              The lid is flipped when closing, so its local coordinates are
//              mirrored; the 0.5W difference exactly offsets 3W against 3.5W so the hole
//              in the lid sits on the upper clip end (48.75) when closed and the hole
//              in the base on the lower end (26.0).
//     y_out    lobe centre, 2W behind the inner wall
//     y_hinge  position of the hinge hook, 3.5W behind the inner wall (= the -Y side)
//     seed_z   seeding plate that makes the hull "catch" on the opposite
//              side too; with a low lid (h < 6.1W) the plate lies down at the floor
//     sides    which sides the blocks are made on (+Y always, -Y with two_sided)
// ---------------------------------------------------------------------------
module clip_support(h, lid, hole_pos) {
    z_out   = wall + h - 1.5*wall;                 // upper lobe
    z_in    = wall + h - (lid ? 3.5 : 3.0)*wall;   // lower lobe (= hole)
    y_out   = inner_y/2 + 2*wall;
    y_hinge = inner_y/2 + 3.5*wall;
    seed_z  = wall + h - 6*wall;
    sides   = two_sided ? [-1,1] : [1];

    difference() {
        union() {
            // beam with the lobes
            hull() {
                for (s = sides) translate([0, s*y_out, z_out])
                    rotate([0,90,0]) cylinder(h = clip_sup_w, d = 3*wall, center = true, $fn = fn_for(3*wall));
                for (s = sides) translate([0, s*y_out, z_in])
                    rotate([0,90,0]) cylinder(h = clip_sup_w, d = 3*wall, center = true, $fn = fn_for(3*wall));
                // seeding plate: makes sure the hull also joins the opposite side
                if (!lid || h > 6.1*wall)
                    translate([0, 0, seed_z]) cube([clip_sup_w, inner_y + 4*wall, 1], center = true);
                else if (two_sided)
                    translate([0, 0, 0.5]) cube([clip_sup_w, inner_y + 4*wall, 1], center = true);
                else
                    translate([0, 0.5*wall, 0.5]) cube([clip_sup_w, inner_y + 3*wall, 1], center = true);
            }
            // hinge hook (base only, one-sided clips only)
            if (!lid && !two_sided) hull() {
                translate([0, -y_hinge, wall + h])
                    rotate([0,90,0]) cylinder(h = clip_sup_w, d = 3*wall, center = true, $fn = fn_for(3*wall));
                translate([0, -y_out, wall + h - wall])
                    cube([clip_sup_w, 0.1, 3*wall], center = true);
            }
            // spine along the whole wall length
            hull() {
                translate([0, 0, wall + h/2]) cube([clip_sup_w, inner_y + 4*wall - 2*skin_inset, h], center = true);
                translate([0, 0, wall/2])     cube([clip_sup_w, inner_y + 2*wall - 2*skin_inset, wall], center = true);
            }
        }
        // threaded holes for the clip bolts
        translate([0, y_out, z_in]) screw_hole(clip_sup_w, bolt_d, hole_pos);
        if (two_sided) translate([0, -y_out, z_in]) screw_hole(clip_sup_w, bolt_d, hole_pos);
        // hole for the hinge pin
        if (!lid && !two_sided) translate([0, -y_hinge, wall + h]) screw_hole(clip_sup_w, bolt_d, hole_pos);
    }
}

// ---------------------------------------------------------------------------
// clip_blocks(h, lid) -- four blocks spread along the walls
//   Two pairs symmetrical about the centre (0.25 * inner_x), because the clips are
//   at the edge of the lid. The order hole_pos 0,1,2,0 comes from the original: the two
//   middle blocks have a conical self-tapping hole, the outer ones a through hole.
//   Unchanged -- it is a functional detail only a printed part can verify.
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
// label() -- engraved caption with the dimensions
//   It is cut at z = wall - engrave_depth, i.e. engrave_depth deep into
//   the INNER face of the part -- on the base and on the lid (on the lid it is the face
//   you look at after opening; it never shows outside). The 180 degree rotation is
//   from the original (the text should read when looking into the box from the clip side); if
//   it comes out upside down, just remove that single rotate([0,0,180]).
//   Text and font can be overridden with label_text / label_font / label_size.
//   If the font is not on the system, OpenSCAD prints "Can't get font" and
//   generates nothing -- then set engrave = false or pick another font.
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
// panel_bosses(body_h, inset) -- screw bosses for the front panel
//   (originally fourSupport(); renamed so the name says what it is for)
//   body_h : inner height of the part, inset : how far the boss top is below the rim
//            -> zz = body_h - inset is the boss height above the floor
//
//   What is subtracted (all children of difference are negative volumes!):
//     - the taper: a cone that evens out the inner corners. A/B is half the diagonal
//       of the interior reduced by 3W, D/E the same with 0.5W -> the cone narrows upwards
//       and near the floor it disappears into the wall (that is why the bosses "vanish" at the bottom)
//     - the panel_gusset() pockets at the front walls
//     - 4x bolt hole + counterbore from the boss top
//     - continuation of the seal groove across the bosses (again as a ring, see
//       seal_groove)
//   The bosses themselves are the only positive body (the union at the start).
// ---------------------------------------------------------------------------
module panel_bosses(body_h, inset) {
    zz = body_h - inset;                    // boss height above the floor
    zt = wall + zz;                         // boss top

    difference() {
        union() {
            // 4 corner bosses
            for (mx = [-1,1], my = [-1,1]) hull() {
                translate([mx*(inner_x/2 - 2*wall), my*(inner_y/2 - 2*wall), wall])
                    cylinder(h = zz, d = 3*wall, $fn = fn_for(3*wall));
                translate([mx*(inner_x/2 - 1*wall), my*(inner_y/2 - 1*wall), wall])
                    cylinder(h = zz, d = 3*wall, $fn = fn_for(3*wall));
            }
        }
        // taper: a cone that evens out the inner corners (subtracted!)
        A = inner_x/2 - 3*wall;
        B = inner_y/2 - 3*wall;
        D = inner_x/2 - 0.5*wall;
        E = inner_y/2 - 0.5*wall;
        translate([0, 0, wall])
            cylinder(h = zz + 0.1, d1 = 2*sqrt(D*D + E*E), d2 = 2*sqrt(A*A + B*B),
                     $fn = fn_for(2*sqrt(D*D + E*E)));
        // pockets for the gussets at the front walls (also subtracted)
        panel_gusset(zz);
        mirror([0,1,0]) panel_gusset(zz);
        // holes for the panel bolts
        for (mx = [-1,1], my = [-1,1]) {
            translate([mx*(inner_x/2 - 2*wall), my*(inner_y/2 - 2*wall), wall + 0.1])
                cylinder(h = zz + 0.1, d = panel_screw_d - 0.3, $fn = fn_for(panel_screw_d));
            // counterbore from the boss top -- identical at all four corners
            translate([mx*(inner_x/2 - 2*wall), my*(inner_y/2 - 2*wall), zt + 0.1 - hole_cs_len])
                cylinder(h = hole_cs_len, d1 = panel_screw_d - 0.3, d2 = panel_screw_d + 0.2,
                         $fn = fn_for(panel_screw_d));
        }
        // continuation of the seal groove across the bosses (again a ring)
        translate([0, 0, wall + body_h - wall])
            difference() {
                rounded_layer(inner_x, inner_y, 6.5*wall + 2*fit_gap, 7*wall + 2*fit_gap, groove_h);
                rounded_layer(inner_x, inner_y, 5.5*wall - 2*fit_gap, 5*wall - 2*fit_gap, groove_h);
            }
    }
}

// Pocket for the gusset at the front wall: a 10 x wall x 10 block with a 20 degree
// cut. It is a negative volume -- it cuts a narrow pocket into the bosses.
module panel_gusset(zz) {
    difference() {
        translate([-5, inner_y/2, wall + zz]) rotate([180,0,0]) cube([10, wall, 10]);
        translate([-6, inner_y/2 - wall, wall + zz]) rotate([200,0,0]) cube([12, wall*1.5, 12]);
    }
}

// ---------------------------------------------------------------------------
// body(h, lid) -- the whole part: base or lid
//   h   : inner height of the part (base_h / lid_h)
//   lid : false = base, true = lid
//
//   Coordinates: z = 0 is the outer face of the part, the cavity starts at z = wall.
//   On the base that is the outer bottom, on the lid the outer top face (when closing, the lid
//   is only flipped, see lid_closed()). Hinge at -Y, clips at +Y.
//
//   The order of operations matters:
//     1. difference(): envelope + ribs + clips - cavity - groove/recess - caption
//     2. then only ADDITIVE parts: seal rib, panel bosses, dividers.
//        Inside the difference() the cavity would erase them.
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
        // the lid caption is skipped when there is a pocket: the pocket walls would cut the text
        if (engrave && !(lid && have_lid_pocket)) label();
        // optional label on the outer lid face
        if (lid && lid_label_text != "") lid_label();
    }
    if (lid) tint(col_rib) seal_rib();
    if (lid ? have_panel_lid : have_panel_base)
        tint(lid ? col_lid : col_base) panel_bosses(h, lid ? panel_inset_lid : panel_inset_base);
    if (compartments != "none" && !lid) tint(col_div) compartment_walls(h);
}


// ============================================================================
// 5. SEPARATE PARTS
// ============================================================================

// ---------------------------------------------------------------------------
// panel_plate() -- front panel (a 2 mm plate with four holes)
//   Profile 4W - 2*play = 0.2 mm smaller than the cavity on each side, so it
//   drops freely into the box. Hole spacing matches the screw bosses.
//   In "dxf" mode only its outline is projected (see dxf_export).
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
// clip(h, hump) -- the spring clip that holds the lid
//   h    : base height (base_h) -- the clip reaches from the base across the lid, so it is
//          derived from the base height, not from clip parameters
//   hump : height of the catch bump (0.5 mm) that snaps behind the rim
//
//   Coordinates: DRAWN IN THE CLOSED ASSEMBLY (y = + clip side, z = height above
//   the floor), because it holds both halves at once -- that is why it turns with the
//   lid in the preview and is rotated separately for printing (clip_printable).
//   The axis of the bolt channel lies along X.
//
//   Construction: two balls/lobes (3.5*D) joined by a neck (1.25*D) and a narrowed
//   arm; the bolt channel and the slots forming the spring are subtracted from them.
//   The coefficients 3.5 / 1.25 / 1.125 are multiples of the BOLT DIAMETER (D), not of
//   the wall thickness -- careful when reading, wall is used in this module only
//   for offsets (2*wall, 3*wall, 5*wall).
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
        // --- negative volumes of the clip ---
        //   first cut: through channel for the bolt in the upper lobe
        //   hull below: cylindrical channel between the lobes
        //   three more hulls: the slot that separates the spring arm from the body
        //   last cut: the eye the arm bends about (hump = bump)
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
// sealing_trowel() -- trowel for sealing compound
//   A helper part from the original design: a head (20 mm ball) and a blade
//   with a cut slot. It prints to the left of the base (see print_layout).
//   It does not affect the function of the box and can be dropped from the layout.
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
// clip_printable() -- clip rotated for printing (bolt channel vertical)
//   Two rotations: -90 about Z and +90 about Y bring the clip
//   from closed-assembly coordinates into a position where it stands on the build plate and
//   the bolt hole is vertical -- it prints without supports.
//   The inner translate is the reference point of the transformation and lies in the MIDDLE
//   of the clip footprint, not at its corner; that is why print_layout() adds
//   a 3*wall reserve so the clips do not touch the other parts.
module clip_printable() {
    rotate([0,0,-90]) rotate([0,90,0])
        translate([-inner_x*0.25 - clip_w/2,
                   -inner_y/2 - 2.5*wall + 1.125*bolt_d,
                   -wall - base_h + 5*wall + 0.625*bolt_d])
            clip(base_h, 0.5);
}


// ============================================================================
// 6. ASSEMBLY / LAYOUT
// ============================================================================

// ---------------------------------------------------------------------------
// HINGE AXIS
//   The bolt centre in the base hook and in the lid lobe. When closed both holes have
//   the same position, so this is the real axis of rotation:
//     hinge_y = -(inner_y/2 + 3.5*wall)   ... 3.5W behind the inner wall (-Y side)
//     hinge_z = wall + base_h             ... height of the base rim
//   The original rotated the lid about the coordinate origin, which at 120 degrees
//   sent the lid out through the bottom (Z = -8.9) -- hence fix no. 7 in the changelog.
// ---------------------------------------------------------------------------
hinge_y = -(inner_y/2 + 3.5*wall);
hinge_z = wall + base_h;

// ---------------------------------------------------------------------------
// swing(a) -- rotates children about the hinge axis by angle a (degrees)
//   It composes as translate(P) * rotate(a) * translate(-P), which is rotation
//   about the point P; P = [0, hinge_y, hinge_z]. A positive angle opens the lid upwards.
// ---------------------------------------------------------------------------
module swing(a) {
    // translate(P) rotate(a) translate(-P) rotates about the point P
    translate([0, hinge_y, hinge_z]) rotate([a, 0, 0]) translate([0, -hinge_y, -hinge_z])
        children();
}

// ---------------------------------------------------------------------------
// lid_closed() -- the lid in the closed position
//   Flip (mirror Z) + shift to (wall + base_h) + (wall + lid_h) = 54.35:
//   this puts the lid mating face exactly on the base rim and the outer lid face
//   on top. The same number is in outer_h, so the two cannot drift apart.
// ---------------------------------------------------------------------------
module lid_closed() {
    translate([0, 0, (wall + base_h) + (wall + lid_h)]) mirror([0,0,1]) {
        body(lid_h, true);
        // the pocket in its working position: the side walls touch the inner lid face,
        // the plate is pocket_gap away from it -- the slot is between them.
        // The double mirror cancels out, so a translation is enough in world space.
        if (have_lid_pocket)
            for (p = lid_pockets)
                translate([0, 0, wall + pocket_gap_eff + pocket_plate_t]) mirror([0,0,1])
                    tint(col_pocket) pocket_insert(p);
    }
}

// ---------------------------------------------------------------------------
// assembly(angle) -- assembly preview
//   The base stands at the origin, the lid is flipped (lid_closed) and rotated about
//   the real hinge axis (swing). The clips turn with the lid because they stay hooked
//   in the lid lobes even when opened.
//   The panel and the trowel are only indicative in the preview ("%" = transparent,
//   they never reach the export).
// ---------------------------------------------------------------------------
// with_gasket: also draw the TPU gasket. The parameter exists because the clearance
// test (tests/gasket-fit.scad) needs the assembly WITHOUT the rubber -- otherwise it
// would measure the rubber against itself.
module assembly(angle, with_gasket = have_gasket, with_insert = have_insert) {
    body(base_h, false);

    // The gasket lies in the base groove. It is visible in the preview because the lid is
    // open -- when closed (open_angle = 0) it is compressed by 25 %, so
    // it would visually overlap the rib. That is physics, not a bug,
    // but it is not suitable for export in that state.
    if (with_gasket) tint(col_gasket) gasket_in_groove();
    if (with_insert) tint(col_insert) insert_in_cell();

    // the lid and the clips turn about the real hinge axis
    swing(angle) {
        lid_closed();
        for (x = [0, -inner_x/2]) translate([x, 0, 0]) tint(col_clip) clip(base_h, 0.5);
    }

    %translate([inner_x/2 + wall, inner_y/2 + 2*wall, 0]) rotate([60,0,0]) sealing_trowel();
    if (have_panel_base || have_panel_lid)
        %translate([0, inner_y/2 + 3.5*wall, -panel_t]) tint(col_panel) panel_plate();
}

// ---------------------------------------------------------------------------
// print_layout() -- parts laid out on the build plate
//   Base at the origin, lid below it (a layout_gap from its lower edge),
//   clips to the right, trowel to the left. All parts are separate bodies,
//   Z = 0 on the build plate, no supports.
//   Watch the build plate size: with the pocket the layout is ~398 x 295 mm
//   (the pocket is rotated 90 degrees to take less width), without the pocket
//   275 x 295 mm. On a 300 x 300 plate set layout_pocket = false and print the pocket
//   separately in mode = "pocket".
// ---------------------------------------------------------------------------
module print_layout() {
    body(base_h, false);

    // lid below the base: a gap from the lower edge of the part
    translate([0, -(inner_y + 8.5*wall + layout_gap), 0]) body(lid_h, true);

    // clips on the right, 3*wall reserve because of the inner reference point
    clip_px = inner_x/2 + 2*wall + layout_gap + 3*wall;
    for (i = [0 : n_clips - 1])
        translate([clip_px + (i >= 2 ? clip_w + layout_gap : 0),
                   (i % 2) * (3*clip_w + layout_gap), 0])
            tint(col_clip) clip_printable();

    // Right column: the gasket rotated 90 degrees. After the rotation its footprint is
    // 2*gasket_half_y wide and 2*gasket_half_x high, so it fits
    // into the strip right of the clips and does not overflow the plate width.
    // The gasket is only a thin ring, so the pocket
    // and the trowel are nested into its opening -- the layout does not have to grow.
    // The Y centre is chosen so that the upper edge of the gasket lies at Y = 0,
    // i.e. so it does not pass the upper edge of the base (that sets the layout depth).
    gask_cx = clip_px + clip_w + layout_gap + gasket_half_y;
    gask_cy = -gasket_half_x;

    // opening inside the gasket (half dimensions)
    nest_x = gasket_half_y - gasket_w;
    nest_y = gasket_half_x - gasket_w;

    if (have_gasket) {
        translate([gask_cx, gask_cy, 0])
            rotate([0, 0, 90]) tint(col_gasket) gasket();

        // pocket in the upper part of the opening, trowel below it
        pkt_d = pocket_d(lid_pockets[0]);   // dimension in X after the rotation
        pkt_w = pocket_w(lid_pockets[0]);   // dimension in Y after the rotation
        pkt_cy = gask_cy + nest_y - layout_gap - pkt_w/2;

        if (have_lid_pocket && layout_pocket)
            translate([0, pkt_cy, 0])
                pocket_layout(gask_cx - pkt_d/2, 90);

        // trowel: the local footprint is X -10..10, Y -1.6..30, so it is
        // shifted by these values so its corner lands at the chosen spot
        translate([gask_cx - 10,
                   gask_cy - nest_y + layout_gap + 1.6, 0])
            sealing_trowel();
    }

    // without the gasket the pocket and the trowel stay where they were before
    if (!have_gasket) {
        if (have_lid_pocket && layout_pocket)
            pocket_layout(clip_px + 3*wall + layout_gap, 90);
        translate([-(inner_x/2 + 2*wall + layout_gap + 10), 0, 0])
            sealing_trowel();
    }
}

// One part for export (mode = "part"). Reason: the common STL from print_layout()
// is one object for the slicer, so a different infill or orientation cannot be set
// per part. Here only part_name is rendered, always
// with its base at Z = 0 and in the orientation it prints in.
module part_export() {
    if      (part_name == "base")   tint(col_base) body(base_h, false);
    else if (part_name == "lid")    tint(col_lid)  body(lid_h, true);
    else if (part_name == "clip")   tint(col_clip) clip_printable();
    // the pocket takes the same path as mode = "pocket" so the output matches
    else if (part_name == "pocket") pocket_layout(0, 0);
    else if (part_name == "trowel") sealing_trowel();
    else if (part_name == "gasket") tint(col_gasket) gasket();
    else if (part_name == "insert") tint(col_insert) insert();
}

// ---------------------------------------------------------------------------
// dxf_export() -- 2D panel outline for laser/plotter
//   projection(cut = true) cuts in the plane Z = 0, so the panel is shifted by half
//   its thickness down so the cut goes through its middle and the outline comes out once.
module dxf_export() {
    projection(cut = true) translate([0, 0, -panel_t/2]) panel_plate();
}


// ============================================================================
// 7. MODE SWITCH
// ============================================================================

// If after opening you look at the back of the lid and cannot see the pocket,
// uncomment these three lines -- OpenSCAD then sets the camera on every render.
// $vpt = [0, 0, 30];
// $vpr = [55, 0, 205];
// $vpd = 700;

// This decides what gets rendered. Nothing else in the file runs,
// so the functions and modules above can be read safely out of context.
if      (mode == "print")  print_layout();
else if (mode == "part")   part_export();
else if (mode == "dxf")    dxf_export();
else if (mode == "pocket") pocket_layout(0, 0);
else                       assembly(open_angle);


/* ============================================================================
   CHANGES AGAINST THE ORIGINAL (rudged-box.scad)

   BUG FIXES
   1. FrontPanelEmbedmentDepthTop = 8+27 (35 mm) was larger than the lid height
      (14.35 mm). The expression heightTOP - 35 = -20.65 went into cylinder(h=-20.65),
      which OpenSCAD silently discards -> enableTOPinside=1 generated no bosses
      and the two "center support" blocks ended up 27 mm below the build plate.
      Now: panel_inset_lid (default 2 mm) + an assert.
   2. The counterbores for the panel bolts were only in one corner at the top, in three
      at the bottom of the base (a copy-paste slip). Now identical at all four.
   3. fourSupport used the global heightBOT for the lid as well -> the groove would be
      cut at the base height. Now the parameter body_h.
   4. The seal rib and groove had the same profile = zero clearance (nominally
      even 0.05 mm interference). Now the constant fit_gap.
   5. The engraved text showed heightTOP+heightBOT (47.35 mm), which is neither the
      inner (43.35) nor the outer (54.35) height. Now the real outer dimensions.
   6. There was no assert at all; the limit conditions lived only in comments.

   PARAMETERS
   + fit_gap, play, hole_clear, hole_taper, hole_cs_len as named
     tolerances; previously the scattered literals 0.4 / 0.2 / 0.3 / 0.6.
   + lid_h in mm (previously 4.1*thickness, a wall change altered the lid too).
   + engrave / engrave_depth / label_font / label_text + lid_label_*
     (text / size / depth / pos / flip) for the lid label.
   + layout_gap instead of the magic shifts 5*thickness and 30*thickness.
   + fn_scale + the function fn_for(d): adaptive segment count (previously 30/60/160/400).
   + two_sided instead of disableHINGE (the name matches the meaning).
   + mode "preview"/"print"/"dxf" instead of arangeForPrint + DXFexport.

   STRUCTURE
   + for loops and mirror instead of copied blocks (4x screw eye,
     6x clipSupport, 4x hull in fourSupport, 2x hinge lobe).
   + panel_bosses/panel_gusset instead of fourSupport with hard-wired globals.
   + empty difference(){union(){...}} and %/# leftovers removed.
   + the seal rib sinks 0.2 mm into the lid (continuous joint, no
     coplanar face; previously the rib only touched the lid wall).

   COMPARTMENTS (new feature)
   + compartments = "none" / "sizes" / "grid". Both modes convert
     to a common cell grid (comp_sx, comp_sy, comp_grid); a divider
     is drawn only where neighbouring cells differ, so merging into
     L-shapes comes out by itself through grid_mask (e.g. ["AABB", "CDDB"]).
   + The dividers are vertical slabs computed in the 2D cavity profile (which is
     prismatic, so 3D is pointless); they are added only AFTER the cavity is
     subtracted, otherwise the cavity would erase them.
   + div_overlap 0.3 mm into the wall and the floor => a continuous joint, no tangent
     face; div_top_clear 0.2 mm below the rim => the lid does not rest on the dividers.
   + comp_h = 0 (full height) or lower walls. The dividers are only in the base;
     in the lid they make no sense, so there is no switch there.
   + The default setup of the file is an example: a symmetrical 3 x 3 grid
     (nine equal compartments), including the same thing written via "sizes".

   LID POCKET (new feature) -- a separate part to be glued in
   + have_lid_pocket + lid_pockets: a list of pockets as rectangles in ratios
     0..1 of the inner footprint -- a pocket can be fitted to a side or several
     can be made (e.g. 25 % from each side). Default: the pocket is enabled
     as a showcase (just like the 3 x 3 grid in the base).
   + The pocket is a flat slot: a plate + side walls on three sides, the mouth on
     the fourth. It is glued by its side walls onto the inner lid face, the slot pocket_gap
     appears between the pocket plate and the lid. The stop rib in the mouth (pocket_rib) prevents
     the contents from falling out.
   + Why a separate part: as part of the lid the pocket plate would be a 120 mm bridge
     and would only print with supports. On its own it prints plate-down on the build plate
     and the side walls grow upwards => no supports.
   + mode = "pocket" renders only the pocket; in the preview the pocket is sunk
     into the lid (lid_closed) so it can be seen in its working position.
   + The pocket outline is trimmed by the lid cavity: it can go right to the wall and
     the corners take over the rounding, so it never reaches into the wall.
   + The lid caption is skipped when the pocket is enabled.

   PREVIEW COLOURS (new feature)
   + show_colors + col_* : every part has its own colour in the preview and in F6,
     so parts can be referred to in the description. color() affects neither geometry
     nor export -- it never reaches the STL/DXF.
   + The pocket recess itself is a hole, so it cannot be coloured; its outline
     is marked by the orange collar (col_pocket).

   LID LABEL (new feature)
   + lid_label_text / _size / _depth / _pos / _flip: an optional engraved
     label on the outer face of the lid. Empty text = disabled, the default state.
   + It is cut 0.8 mm into the outer face, so it prints in the first layers
     (the outer lid face lies on the build plate when printing).
   + Rotation: the text is cut into the bottom face of the lid, so it is rotated by 180
     degrees (lid_label_flip). Verified by rendering all four variants:
     without the rotation and with mirroring the label is upside down or mirrored.

   TPU SEALING (new feature, optional)
   + have_gasket + gasket_squish / gasket_play / gasket_chamfer: a cord for the
     existing base groove that the rib on the lid compresses. For better water
     resistance than plastic on plastic.
   + The dimensions are not estimated but derived: gasket_space = groove_h - 0.1 -
     rib_h = 1.75 mm of free space, from it the height via the required compression
     (2.33 mm at 25 %) and the width from the groove width at the bottom (1.85 mm with
     0.1 mm clearance per side). The cord centre comes out at 6*wall, i.e. exactly under
     the rib centre -- that is no coincidence, both derive from the same outlines.
   + It prints flat (linear_extrude of the footprint), so without supports;
     the top has a 45 degree chamfer so the rubber is easier to press into the groove.
   + In the common layout (mode = "print") the gasket is rotated by 90 degrees
     and the pocket and the trowel are nested into its opening -- the gasket is only a thin
     ring, so the layout did not have to grow: 384.7 x 295.4 mm
     (previously 397.6 x 295.4 without the gasket). CI watches it (stlcheck --fit 400 300).
   + In the assembly preview it shows in the base groove (black, col_gasket) -- the lid
     is open in the preview, so nothing collides. At open_angle = 0 the cord is
     compressed and visually overlaps the rib; that is physics, not a bug.
   + have_gasket defaults to true so it can be seen in the preview.
     For a box without a gasket just switch it to false.

   TPU INSERT FOR A COMPARTMENT (new feature, optional)
   + have_insert + insert_cell: a plate with a matrix of holes for one grid
     cell. Items are pressed into the holes and held by friction -- the hole
     is smaller than the item by insert_grip. Example: adapters between RF
     connectors (BNC, N, SMA, PL).
   + Dimensions are derived from the cell: width and depth = comp_sx/comp_sy
     minus 2*insert_play, number of holes = as many as fit at a pitch of hole
     diameter + insert_wall_t. The defaults give 4 x 2 holes of 14.1 mm in a
     68.7 x 37 mm cell.
   + The corner radius must be at least the cavity radius (ins_corner_r =
     (5.5*wall - 2*fit_gap)/2), otherwise the insert in a corner cell pushes
     into the rounded wall. The test found it: a 60.5 mm3 collision.
   + The insert sits 0.01 mm above the cavity floor for the same reason as
     the gasket -- otherwise it lies face on face.
   + It is not part of the shared layout: the gasket opening already holds the
     pocket and the trowel and there is no room elsewhere. Export it
     separately, part_name = "insert".
   + tests/insert-fit.scad in CI: the intersection with the assembly must be
     zero. The negative control (insert_play = -1) gives 1121 mm3, so the
     test has teeth.

   CUSTOMIZER AND LANGUAGE VARIANTS
   + Section 1 is split into groups [1 Box dimensions] to [9 View and
     colours]; every parameter has a description on its own line and, where
     it makes sense, a range or a value list. Derived values sit in the
     Hidden group so they do not clutter the form.
   + lid_h is given in mm (14.35) instead of 4.1*wall: the Customizer only
     shows literals, an expression would not appear there.
   + English variant rugged-box-v2-en.scad. The code must be identical
     character by character; only comments and assert texts may differ --
     tools/check-lang.py checks it in CI together with a comparison of the
     rendered geometry.

   EXPORT PER PART (new feature)
   + mode = "part" + part_name (base / lid / clip / pocket / trowel):
     renders only one part, with its base at Z = 0 and in the orientation it
     prints in. Why: the common layout from print_layout() is one object for the slicer,
     so infill or orientation cannot be set for each part
     separately. The pocket takes the same path as mode = "pocket",
     so the output matches.
   + tools/export.sh renders all Release outputs into dist/
     (common layout, five parts, DXF); it can use the docker image or a
     local binary (OPENSCAD=/path/to/openscad).
   + exports/rugged-box-v2-panel-base.dxf is in git: a small text file
     that can be read in a diff. CI watches for drift against the model (the output is
     byte-identical across OpenSCAD versions, verified 2026.11.14 vs 2026.11.23).

   FONT FOR THE LABEL (a note on the environment, not on the model)
   + label_font must be resolvable by fontconfig. On this machine the fontconfig
     cache was damaged: fc-match returned OpenDyslexic-Bold.woff for anything
     and FreeType cannot load .woff, so text() reported
     "Can't get font" even for fonts OpenSCAD listed in its own list.
     Fix: move ~/.cache/fontconfig away and run fc-cache -f.
   + Snap has a redirected home (Help/About: User Documents Path is
     ~/snap/<package>/<revision>), so its fontconfig has its own cache
     and a fix in ~/.cache does not apply to it. Copying .ttf files into
     ~/snap/openscad-nightly/<revision>/.local/share/fonts works -- that is the first
     path in "OpenSCAD font path" (also in Help/About).
   + Permanently: copies of the fonts in ~/.local/share/fonts and the variable OPENSCAD_FONT_PATH
     pointing to that folder via ~/.config/environment.d/*.conf (GUI) and ~/.bashrc
     (terminal). Verified with a test using an empty fontconfig: the variable EXTENDS
     the default list, it does not replace it (both Liberation Sans and Carlito were still found).
   + A check that the text really entered the geometry: Facets 9996 with the label
     against 7278 without -- a difference of 2718 triangles for "Testovací název".
     A "Can't get font" warning in the console means it was not generated.
   + textmetrics() in nightly 2026.11 returns the object {size, advance}, not an array.
     The function label_width() therefore tries both (m.size[0], otherwise m[0]);
     with metrics[0] the comparison came out as undefined <= number.

   FIX: FEATURES ON THE SHELL (skin_inset)
   + Features added to the shell ended exactly on its surface -- outer
     (inner_x + 4*wall), inner (inner_x + 2*wall) and front faces.
     Coplanar contact creates edges with four faces in the mesh; trimesh
     (independent validation) reports them as "not watertight". It did not
     matter for printing, but it is a real defect, not a measurement
     artefact.
   + New constant skin_inset = 0.2 mm: feature widths shrink by
     2*skin_inset, so the edge ends 0.2 mm below the surface. The joint
     stays continuous (the feature still reaches into the wall) and it is
     invisible in print. Applies to clip_ribs and the spine in clip_support.
   + Result: the lid went from 8 non-manifold edges (4 physical) to 4 (2
     physical); the base is clean. The remaining two edges sit in the rib
     that penetrates the cavity: where the rib's side face meets the cavity
     wall.
   + A variant with a gap (rib 0.2 mm off the wall) was tried and REJECTED:
     it removes 0.45 % of the lid volume and 1.0 % of the base, but above all
     it cuts the rib-to-wall contact (924 mm2 in the base, 402 mm2 in the
     lid). The wall locally loses its stiffener: the wall+rib section has
     96.5 mm4/mm against 3.57 mm4/mm for the bare wall, about 27x. And it
     does not satisfy trimesh either -- the mesh is then topologically
     closed (E = 3F/2, Euler -12), but trimesh merges 46 vertex pairs
     1.8e-15 mm apart (float32 in the STL), which creates duplicate faces
     and it still reports "not watertight". So the variant with the rib
     embedded in the wall stays; the 2 edges are a documented cosmetic
     defect.
   + stlcheck.py now counts non-manifold edges from exact coordinates
     (rounding would erase them); open edges are still counted with
     rounding, which heals hairline cracks from float32.

   PREVIEW FIX
   7. The lid rotated about the coordinate origin, not about the hinge axis
      (y = -69.75, z = 36.5). At open_angle = 120 the result was Z = -8.9,
      so the lid passed through the base and stuck out below the build plate. Now the module
      swing() rotates about the real axis; at 60-150 degrees the intersection of
      lid and base is zero (verified by a boolean for 0/30/60/90/120/150).
   ============================================================================ */
