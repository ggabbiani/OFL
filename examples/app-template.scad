/*
 * OFL application template.
 *
 * A multi-part project skeleton meant to be copied as the starting point of
 * new OFL applications. The example model is a small stand made of three
 * printable parts:
 *
 * - base   : bottom plate with four pass-through holes;
 * - spacer : four spacers (fl_Spacer()) between the plates;
 * - cover  : top plate with four pass-through holes;
 *
 * fastened by four M3 cap screws (fl_Screw()) with washers and nuts, passing
 * through cover, spacers and base. The screws are vitamins, mounted by the
 * spacers through their FL_MOUNT verb.
 *
 * The customizer exposes two independent selections:
 *
 * - MODE: the project phase
 *   - "dev"  : development, the parts flagged in the [Dev] tab are
 *              highlighted (FL_ADD in DEBUG) and drawn with the debug
 *              context enabled (symbols, labels, dimension lines…) plus
 *              their local axes;
 *   - "test" : the complete assembled model, all the needed verbs enabled
 *              (vitamins included) and debug assertions active;
 *   - "print": printable parts only (no vitamins), each one placed in its
 *              printing position and orientation;
 * - PART: the part to be drawn, "all" means all of them.
 *
 * How to adapt it:
 *
 * 1. replace the parameters in the [Model] tab with the ones of your project;
 * 2. build all the objects in the 'Objects' section through their
 *    constructors (constructors must not read runtime contexts);
 * 3. write one module per part, drawing it in its native position: the verbs
 *    come from part_verbs() and the verb attributes from part_context{};
 * 4. list the parts in PARTS and in the PART customizer menu (the customizer
 *    can't build a menu from a list, so the two must be kept aligned by
 *    hand), add a DEV_<part> flag in the [Dev] tab and register the part in
 *    the dispatcher at the end of the file, with its assembly and printing
 *    positions.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../lib/OFL/artifacts/spacer.scad>
include <../lib/OFL/vitamins/screw.scad>

use <../lib/OFL/foundation/bbox-engine.scad>
use <../lib/OFL/foundation/mngm-engine.scad>
use <../lib/OFL/foundation/type-engine.scad>

$fn           = 50;           // [3:100]
// Default color for printable items (i.e. artifacts)
$fl_filament  = "DodgerBlue"; // [DodgerBlue,Blue,OrangeRed,SteelBlue]

/* [Application] */

// project phase
MODE  = "test"; // [dev,test,print]
// part to be drawn (keep aligned with PARTS)
PART  = "all";  // [all,base,spacer,cover]

/* [Dev] */

// base under development
DEV_BASE      = false;
// spacers under development
DEV_SPACER    = true;
// cover under development
DEV_COVER     = false;
// show symbols on the parts under development
DEBUG_SYMBOLS     = false;
// show labels on the parts under development
DEBUG_LABELS      = false;
// show dimension lines on the parts under development
DEBUG_DIMENSIONS  = true;
// run debug assertions on the parts under development
DEBUG_ASSERTIONS  = true;
// debug color (instead of filament) on the parts under development
DEBUG_COLOR       = false;

/* [Model] */

// plate size
PLATE_SIZE  = [60,40];
// plate thickness
PLATE_T     = 3;      // [1:0.5:6]
// hole distance from the plate edges
MARGIN      = 6;      // [4:0.5:10]
// spacer height
SPACER_H    = 20;     // [5:1:50]
// spacer minimum external ⌀
SPACER_D    = 8;      // [6:0.5:12]
// gap between parts when laid out for printing
PRINT_GAP   = 5;      // [1:1:20]

/* [Hidden] */

fl_status();

//**** Parts registry **********************************************************

// all the parts of the project, keep aligned with the PART customizer menu
PARTS = ["base","spacer","cover"];

assert(PART=="all" || search([PART],PARTS)!=[[]],str("Unknown part '",PART,"'"));

//! true when «part» is under development (dev mode only)
function dev(part) =
  MODE=="dev" && (
      part=="base"    ? DEV_BASE
    : part=="spacer"  ? DEV_SPACER
    : part=="cover"   ? DEV_COVER
    : assert(false,str("Unknown part '",part,"'")) undef
  );

//! true when «part» must be drawn
function selected(part) = PART=="all" || PART==part;

/*!
 * Verbs of «part» in the current mode:
 *
 * - «printable» verbs (the part geometry) are always used;
 * - «vitamins» verbs (FL_ASSEMBLY, FL_MOUNT…) are dropped in print mode;
 * - FL_AXES is added to the parts under development.
 */
function part_verbs(part,printable=FL_ADD,vitamins=[]) = concat(
  printable,
  MODE!="print" ? vitamins : [],
  dev(part) ? [FL_AXES] : []
);

/*!
 * Root and debug context of «part» in the current mode, set for its
 * children(): parts under development are highlighted and debugged, the
 * others drawn normally.
 *
 * Children context:
 *
 * | Name           | Context  | Description                              |
 * | -------------- | -------- | ---------------------------------------- |
 * | $FL_ADD        | Children | "DEBUG" for the parts under development  |
 * | $FL_ASSEMBLY   | Children | always "ON"                              |
 * | $FL_AXES       | Children | always "ON"                              |
 * | $FL_MOUNT      | Children | always "ON"                              |
 * |                | Children | see fl_dbg_Context{}                     |
 */
module part_context(part) let(
  dbg = dev(part)
) fl_dbg_Context(
    symbols     = dbg && DEBUG_SYMBOLS,
    labels      = dbg && DEBUG_LABELS,
    dimensions  = dbg && DEBUG_DIMENSIONS,
    assertions  = MODE=="test" || (dbg && DEBUG_ASSERTIONS),
    // explicit: fl_dbg_Context{} default is true
    color       = dbg && DEBUG_COLOR
  ) let(
    $FL_ADD       = dbg ? "DEBUG" : "ON",
    $FL_ASSEMBLY  = "ON",
    $FL_AXES      = "ON",
    $FL_MOUNT     = "ON"
  ) children();

//**** Objects *****************************************************************

/*
 * All the objects are built here, once, through their constructors. The
 * application parts not provided by OFL (here the plates) are OFL objects as
 * well: a constructor building them by fl_Object() plus an engine driven by
 * fl_vmanage{}.
 */

// plate property getters in their own namespace
function plate_holes(type,value)  = fl_property(type,"plate/hole positions",value);
function plate_screw(type,value)  = fl_property(type,"plate/screw",value);

//! plate constructor: «size» is [x,y,thickness], «holes» a list of 2d points
function Plate(name,size,holes,screw) = fl_Object(
  bbox            = [[-size.x/2,-size.y/2,0],[size.x/2,size.y/2,size.z]],
  name            = name,
  supported_verbs = [FL_ADD,FL_BBOX],
  others          = [
    plate_holes(value=holes),
    plate_screw(value=screw),
  ]
);

//! plate engine: a slab drilled at its holes by its own screw
module plate(verbs=FL_ADD,this,octant,direction)
  fl_vmanage(verbs,this,octant=octant,direction=direction)
    if ($this_verb==FL_ADD)
      fl_color()
        difference() {
          fl_bb_add($this_bbox);
          // pass-through drill from the top face
          for (h=plate_holes(this))
            translate([h.x,h.y,$this_size.z])
              fl_screw(FL_DRILL,plate_screw(this),$FL_DRILL=$FL_ADD);
        }
    else if ($this_verb==FL_BBOX)
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

holes   = [
  for (x=[-1,+1],y=[-1,+1])
    [x*(PLATE_SIZE.x/2-MARGIN),y*(PLATE_SIZE.y/2-MARGIN)]
];
// whole screw stack: cover + spacer + base
stack   = 2*PLATE_T+SPACER_H;
screw   = fl_Screw(M3_cap_screw,thickness=stack,head_washer="default",nut_washer="default",nut="default");
spacer  = fl_Spacer(h_min=SPACER_H,d_min=SPACER_D,screw_size=fl_nominal(screw));
base    = Plate("base",[PLATE_SIZE.x,PLATE_SIZE.y,PLATE_T],holes,screw);
cover   = Plate("cover",[PLATE_SIZE.x,PLATE_SIZE.y,PLATE_T],holes,screw);

//**** Parts *******************************************************************

/*
 * One module per part, drawing it in its native position (the dispatcher
 * moves it in assembly or printing position). Each part takes its verbs from
 * part_verbs() and its attributes from part_context{}.
 */

module base_part()
  part_context("base")
    plate(part_verbs("base"),base);

module cover_part()
  part_context("cover")
    plate(part_verbs("cover"),cover);

//! a single spacer, mounting its screw (with washers and nut) in FL_MOUNT
module spacer_part()
  part_context("spacer")
    fl_spacer(part_verbs("spacer",vitamins=FL_MOUNT),spacer,$fl_thickness=[[0,0],[0,0],[PLATE_T,PLATE_T]])
      fl_screw(
        [FL_ADD,FL_ASSEMBLY],screw,
        head_washer="default",nut_washer="default",nut="default",
        $fl_thickness=$spc_thickness,
        $FL_ADD=$FL_MOUNT,$FL_ASSEMBLY=$FL_MOUNT
      );

//**** Dispatcher **************************************************************

/*
 * Every part is moved in its assembly position (dev and test modes) or in its
 * printing position (print mode). When printing a single part, it is placed
 * at the origin ready for the STL export.
 */
spacer_d  = fl_bb_size(spacer).x;
print_all = MODE=="print" && PART=="all";

if (selected("base"))
  base_part();

if (selected("spacer"))
  for (i=[0:len(holes)-1])
    let(
      asm   = [holes[i].x,holes[i].y,PLATE_T],
      // spacers in a row in front of the plates
      print = [
        (i-(len(holes)-1)/2)*(spacer_d+PRINT_GAP),
        print_all ? -(PLATE_SIZE.y+spacer_d)/2-PRINT_GAP : 0,
        0
      ]
    ) translate(MODE=="print" ? print : asm)
        spacer_part();

if (selected("cover"))
  let(
    asm   = +Z(PLATE_T+SPACER_H),
    // side by side with the base
    print = print_all ? +X(PLATE_SIZE.x+PRINT_GAP) : O
  ) translate(MODE=="print" ? print : asm)
      cover_part();
