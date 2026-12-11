/*!
 * PSU vitamin definitions.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../foundation/grid.scad>
use <../foundation/hole-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/util.scad>
include <../foundation/unsafe_defs.scad>

include <screw.scad>
include <../../ext/NopSCADlib/lib.scad>

//! namespace for PSU engine
FL_PSU_NS  = "psu";

// ***** PSU MeanWell RS-25-5 25W 5V 5A ***************************************

FL_PSU_MeanWell_RS_25_5 = let(
    size  = [51,78,28],
    pcb_t = 1.6,
    // sheet metal thickness
    t     = 1,
    // TODO: terminal must become a stand-alone vitamin
    term_ways = 5,
    term_step = 7.62,
    term_esz  = [1.62,11,12],
    bbox      = [
      [-size.x/2, -term_esz.y,  0     ],  // negative corner
      [+size.x/2,  size.y,      size.z],  // positive corner
    ]
  ) fl_Object(bbox,
    name            = "PSU MeanWell RS-25-5 25W 5V 5A",
    engine          = FL_PSU_NS,
    // FL_ASSEMBLY is not implemented: containers propagating it to
    // heterogeneous children must set $fl_ignore_unsupported_verbs (see
    // fl_ignoreUnsupportedVerbs())
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_DRILL,FL_LAYOUT,FL_MOUNT],
    others          = [
      // cutout on the terminal side, for wiring
      fl_preferredCutouts(value=[-Y]),
    fl_screw_specs(value=M3_cs_cap_screw),
    ["pcb thickness",       pcb_t],

    ["terminal screw",      M3_pan_screw  ],
    ["terminal ways",       term_ways     ],
    ["terminal step",       term_step     ],
    ["terminal edge size",  term_esz      ],

    ["grid diameter",       4.4],
    ["grid diagonal delta", 1.6],
    ["grid thickness",      t],
    ["grid surfaces",       [
      [-FL_X,[size.z, size.y, t]],
      [+FL_Z,[size.x, size.y, t]],
      [+FL_Y,[size.x, size.z, t]],
      [-FL_Y,[size.x, 9,      t]],
      [+FL_X,[size.z, size.y, t]],
      [-FL_Z,[size.x, size.y, t]],
    ]],
    fl_holes(value=[
      fl_Hole([25.5,8.75,14], 3,  +X, pcb_t),
      fl_Hole([25.5,75,14],   3,  +X, pcb_t),
      fl_Hole([0,12,0],       3,  -Z, pcb_t),
      fl_Hole([0,67,0],       3,  -Z, pcb_t),
      fl_Hole([-size.x/2+6.2,size.y,10],3,+Y,pcb_t),
    ]),
    fl_vendor(value=
      [
        ["Amazon",  "https://www.amazon.it/gp/product/B00MWQDAMU/"],
      ]
    ),
    // fl_director(value=-FL_Y),fl_rotor(value=-FL_X),
  ]);

FL_PSU_MeanWell_RS_15_5 = let(
    size      = [51,62.5,28],
    pcb_t     = 1.6,
    // sheet metal thickness
    t         = 1,
    // TODO: terminal must become a stand-alone vitamin
    term_ways = 5,
    term_step = 7.62,
    term_esz  = [1.62,11,12],
    bbox      = [
      [-size.x/2, -term_esz.y,  0     ],  // negative corner
      [+size.x/2,  size.y,      size.z],  // positive corner
    ]
  ) fl_Object(bbox,
    name            = "PSU MeanWell RS-15-5 15W 5V 3A",
    engine          = FL_PSU_NS,
    // FL_ASSEMBLY is not implemented: containers propagating it to
    // heterogeneous children must set $fl_ignore_unsupported_verbs (see
    // fl_ignoreUnsupportedVerbs())
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_DRILL,FL_LAYOUT,FL_MOUNT],
    others          = [
      // cutout on the terminal side, for wiring
      fl_preferredCutouts(value=[-Y]),
    fl_screw_specs(value=M3_cs_cap_screw),
    ["pcb thickness",       pcb_t],

    ["terminal screw",      M3_pan_screw  ],
    ["terminal ways",       term_ways     ],
    ["terminal step",       term_step     ],
    ["terminal edge size",  term_esz      ],

    ["grid diameter",       4.4],
    ["grid diagonal delta", 1.6],
    ["grid thickness",      t],
    ["grid surfaces",       [
      [-FL_X,[size.z, size.y, t]],
      [+FL_Z,[size.x, size.y, t]],
      [+FL_Y,[size.x, size.z, t]],
      [-FL_Y,[size.x, 9,      t]],
      [+FL_X,[size.z, size.y, t]],
      [-FL_Z,[size.x, size.y, t]],
    ]],
    fl_holes(value=[
      fl_Hole([size.x/2,     11.9,   15.1  ],3,+X, pcb_t),
      fl_Hole([size.x/2,     size.x, 15.1  ],3,+X, pcb_t),
      fl_Hole([0,            8.75,   0     ],3,-Z, pcb_t),
      fl_Hole([0,            47.85,  0     ],3,-Z, pcb_t),
      fl_Hole([-size.x/2+6.2,  size.y, 10  ],3,+Y, pcb_t),
    ]),
    fl_vendor(value=
      [
        ["Amazon",  "https://www.amazon.it/gp/product/B00MWQD43U/"],
      ]
    ),
    // fl_director(value=-FL_Y),fl_rotor(value=-FL_X),
  ]);

FL_PSU_INV = fl_Inventory([
  FL_PSU_MeanWell_RS_25_5,
  FL_PSU_MeanWell_RS_15_5,
]);

/*!
 * PSU engine.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name             | Context   | Description                                                       |
 * | ---------------- | --------- | ----------------------------------------------------------------- |
 * | $fl_thickness    | Parameter | Used during FL_CUTOUT, FL_DRILL and FL_MOUNT (see also fl_canonicalThickness()) |
 * | $fl_tolerance    | Parameter | Used during FL_CUTOUT (see fl_canonicalTolerance())                   |
 * |                  | Children  | see fl_hole_Context{} (FL_LAYOUT)                                 |
 * |                  | Children  | see fl_vmanage{} Children context                                 |
 */
module fl_psu(
  //! MANDATORY verb or list of verbs: see fl_supportedVerbs(), plus FL_AXES
  verbs,
  //! MANDATORY
  type,
  //! FL_LAYOUT directions in floating semi-axis list form
  lay_direction=[+X,+Y,-Z],
  //! translation applied to cutout (default 0)
  cut_drift=0,
  /*!
   * Cutout direction list in floating semi-axis list (see also
   * fl_tt_isAxisList()). The only supported direction is -Y (the terminal
   * side), the cutout being the terminal block section.
   *
   * Example:
   *
   *     cut_dirs=[-Y,+Z]
   *
   * the cutout is performed along -Y only (+Z is not supported).
   *
   *     cut_dirs=undef
   *
   * the cutout is performed along all the supported directions (i.e. -Y).
   *
   *     cut_dirs=[]
   *
   * no cutout is performed.
   */
  cut_dirs,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
  ) {
  assert(verbs!=undef);
  assert(type!=undef);

  function terminal_size(type)     = let(
      term_ways   = fl_get(type,"terminal ways"),
      term_step   = fl_get(type,"terminal step"),
      term_esz    = fl_get(type,"terminal edge size")
    ) [
      term_step*term_ways+term_esz.x,
      term_esz.y,
      term_esz.z
    ];

  pcb_color   = "#FCD67E";
  pcb_t       = fl_get(type,"pcb thickness");
  holes       = fl_holes(type);

  screw       = fl_screw_specs(type);
  screw_r     = screw_radius(screw);


  term_screw  = fl_get(type,"terminal screw");
  term_ways   = fl_get(type,"terminal ways");
  term_step   = fl_get(type,"terminal step");
  term_esz    = fl_get(type,"terminal edge size");
  term_size   = terminal_size(type);

  cut_dirs    = fl_cut_dirs(cut_dirs,type);

  grid_d      = fl_get(type,"grid diameter");
  grid_t      = fl_get(type,"grid thickness");
  grid_faces  = fl_get(type,"grid surfaces");
  grid_shift  = grid_d + fl_get(type,"grid diagonal delta");

  bent_sheet  = fl_folding(faces=grid_faces);
  cbox        = fl_bb_corners(bent_sheet); // case box
  cbox_sz     = cbox[1]-cbox[0];
  bbox        = fl_bb_corners(type);
  bbox_sz     = bbox[1]-bbox[0];

  pcb_size    = [cbox_sz.x-2*grid_t,cbox_sz.y-grid_t,pcb_t];


  module terminal() {
    module flange() {
      r=0.5;
      s=[term_esz.z,term_esz.y,term_esz.x];
      // fl_color(grey20)
      translate(-fl_Y(s.y/2))
      translate(fl_Z(s.y))
      rotate(90,FL_Y)
      translate([r,r])
      minkowski() { // dimensione risultante = [12,11]
        cube([s.x-r*2,s.y-r*2,s.z/2]);
        cylinder(r=r,h=s.z/2);
      }
    }
    translate(-fl_X(term_size.x/2)) {
      for(i=[0:term_ways-1]) translate(i*fl_X(term_step)) {
      // for(i=[0:0]) translate(i*fl_X(term_step)) {
        // base
        fl_color(grey(20))
        let(size=[term_step+term_esz.x, term_esz.y, 8])
        translate([size.x/2,0, 5-size.z/2])
        cube(size=size, center=true);
        // gruppo vite
        translate([(term_step+term_esz.x)/2,0,5])
          fl_color("silver") {
            translate(fl_Z(0.75)) {
              translate(fl_Z(1))
                screw(term_screw,8);
              cube(size=[5.9, 5.9, 1.5], center=true);
            }
            translate(fl_Z(0.25))
            cube(size=[5, 8, 0.5], center=true);
          }
        // flangia laterale
        fl_color(grey(20)) flange();
      }
      // flangia laterale di chiusura
      fl_color(grey(20))
      translate(fl_X((term_ways)*term_step))
      flange();
    }
  }

  module do_add() {
    difference() {
      // case box as a bent sheet metal
      fl_bend(type=bent_sheet,octant=+Y+Z)
        linear_extrude(fl_bb_size($bend_sheet).z)
          difference() {
            // 2d surface fitting the calculated $bend_sheet size
            fl_bb_add(corners=fl_bb_corners($bend_sheet),mode="2d");
            // grid on face 4 (normal +Y) and part of face 1 (normal +Z)
            if (search($bend_fid,[4,1]))
              fl_grid_layout(origin=[0,grid_d],r_step=grid_shift,bbox=[$bend_C,$bend_M] + [[grid_shift,-grid_shift],-[5,9]],clip=false)
                fl_circle(d=grid_d);
            // grid on face 0,1 (normal -X and +Z)
            if (search($bend_fid,[0,1]))
              fl_grid_layout(origin=[2*grid_shift,1.5*grid_shift],r_step=grid_shift,bbox=[$bend_A,$bend_F] + [[1,5],-[5,3]],clip=false)
                fl_circle(d=grid_d);
          }
      // screw holes
      fl_holes(holes);
    }
    // pcb
    fl_color(pcb_color)
      translate([0,0,5.5-pcb_t/2])
        fl_cube(size=pcb_size, octant=+Y);
    placed_terminal();
  }

  module placed_terminal()
    translate([-((cbox_sz.x-2)-term_size.x)/2,-term_size.y/2+5.5,term_size.z/2+5.0])
      rotate(90,FL_X) terminal();

  /*
   * The terminal block protrudes from the case: the cutout starts from the
   * case -Y surface, its length being the terminal block depth plus the
   * thickness. The terminal block is trimmed at a quarter of its depth: near
   * the case its body is solid, so that its section is a filled rectangle
   * (outwards only flanges and screws are met).
   */
  module do_cutout()
    fl_cutoutLoop(cut_dirs, fl_preferredCutouts($this))
      if ($co_preferred)
        fl_new_cutout($this_bbox,$co_current,
          drift         = cut_drift-term_esz.y,
          trim          = Y(term_esz.y/4),
          $fl_thickness = fl_thickness($co_current)+term_esz.y,
          $fl_tolerance = fl_tolerance($co_current)
        ) placed_terminal();

  module do_bbox() {
    fl_bb_add(bbox,$FL_ADD=$FL_BBOX);
  }

  module do_mount()  {
    do_layout() let(
        t   = fl_thickness($hole_n)
      ) translate(t*$hole_n)
        fl_screw(type=fl_Screw(screw,longer_than=t+grid_t),direction=[$hole_n,0],$FL_ADD="ON");
  }

  module do_drill()  {
    do_layout() let(
        t = fl_thickness($hole_n)
      ) translate(-grid_t*$hole_n)
        // exceeds the exit face by $FL_EPSILON
        fl_cylinder(d=$hole_d,h=t+grid_t+$FL_EPSILON,octant=+Z,direction=[$hole_n,0]);
  }

  module do_layout() {
    fl_lay_holes(holes,lay_direction)
      children();
  }

  fl_vmanage(verbs,type,octant=octant,direction=direction) {
    if ($this_verb==FL_ADD)
      do_add();

    else if ($this_verb==FL_BBOX)
      do_bbox();

    else if ($this_verb==FL_CUTOUT)
      do_cutout();

    else if ($this_verb==FL_DRILL)
      do_drill();

    else if ($this_verb==FL_LAYOUT)
      do_layout() children();

    else if ($this_verb==FL_MOUNT)
      do_mount();
  }
}
