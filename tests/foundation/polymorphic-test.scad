/*
 * fl_vmanage{} usage example, implementing a NopSCADlib IEC wrapper engine.
 *
 * NOTE: this file is generated automatically from 'template-3d.scad', any
 * change will be lost.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

//**** TEST_INCLUDES ***********************************************************
include <../../lib/ext/NopSCADlib/core.scad>
include <../../lib/ext/NopSCADlib/vitamins/iecs.scad>

include <../../lib/OFL/vitamins/screw.scad>
use <../../lib/OFL/foundation/test-engine.scad>

//**** TAB_PARAMETERS **********************************************************
// number of segments
$fn            = 50;           // [3:100]
// Default color for printable items (i.e. artifacts)
$fl_filament   = "DodgerBlue"; // [DodgerBlue,Blue,OrangeRed,SteelBlue]
// When false polyRound() is disabled
$fl_polyround  = true;
// clearance: "undef" or scalar (see fl_parm_parse())
$fl_clearance  = "undef";
// tolerance: "undef" or scalar (see fl_parm_parse())
$fl_tolerance  = "undef";
// thickness: "undef", scalar or semi-axis list like "-z=2, ±x=1" (see fl_parm_parse())
$fl_thickness  = "undef";

//**** TAB_Debug ***************************************************************
/* [Debug] */

DEBUG_ASSERTIONS  = false;
DEBUG_COMPONENTS  = ["none"];
DEBUG_COLOR       = false;
DEBUG_DIMENSIONS  = false;
DEBUG_LABELS      = false;
DEBUG_SYMBOLS     = false;

//**** TAB_Verbs ***************************************************************
/* [Supported verbs] */

// adds shapes to scene.
$FL_ADD       = "ON";   // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds local reference axes
$FL_AXES      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds a bounding box containing the object
$FL_BBOX      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of predefined cutout shapes (+X,-X,+Y,-Y,+Z,-Z)
$FL_CUTOUT    = "OFF";   // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of predefined drill shapes (like holes with predefined screw diameter)
$FL_DRILL     = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of user passed accessories (like alternative screws)
$FL_LAYOUT    = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// mount shape through predefined screws
$FL_MOUNT      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

//**** TAB_Placement ***********************************************************
/* [3D Placement] */

X_PLACE = "undef";  // [undef,-1,0,+1]
Y_PLACE = "undef";  // [undef,-1,0,+1]
Z_PLACE = "undef";  // [undef,-1,0,+1]

//**** TAB_Direction ***********************************************************
/* [Direction] */

DIR_NATIVE  = true;
// ARBITRARY direction vector
DIR_Z       = [0,0,1];  // [-1:0.1:+1]
// rotation around
DIR_R       = 0;        // [-360:360]

//**** TAB_Dimensions **********************************************************


//**** TAB_TEST ****************************************************************
/* [Polymorph] */

T             = 2.5;  // [0:0.1:5]

/* [Hidden] */

//**** TEST_PROLOGUE ***********************************************************
$dbg_Assert     = DEBUG_ASSERTIONS;
$dbg_Dimensions = DEBUG_DIMENSIONS;
$dbg_Color      = DEBUG_COLOR;
$dbg_Components = DEBUG_COMPONENTS[0]=="none" ? undef : DEBUG_COMPONENTS;
$dbg_Labels     = DEBUG_LABELS;
$dbg_Symbols    = DEBUG_SYMBOLS;

direction       = DIR_NATIVE    ? undef : [DIR_Z,DIR_R];
octant          = fl_parm_Octant(X_PLACE,Y_PLACE,Z_PLACE);

fl_status();

// end of automatically generated code
module engine(thick) let(
  nop   = fl_nopSCADlib($this),
  screw = iec_screw(nop)
) if ($this_verb==FL_ADD)
    iec(nop);

  else if ($this_verb==FL_BBOX)
    fl_bb_add(corners=$this_bbox,$FL_ADD=$FL_BBOX);

  else if ($this_verb==FL_CUTOUT) {
    assert(is_num(thick))
    if (thick>=0)
      iec_holes(nop, h=thick+iec_flange_t(nop));

  } else if ($this_verb==FL_DRILL) {
    assert(is_num(thick))
    if (thick)
      iec_screw_positions(nop)
        fl_screw(FL_DRILL,fl_Screw(screw,length=thick),$fl_thickness=thick);

  } else if ($this_verb==FL_LAYOUT) {
    translate(+Z(iec_flange_t(nop)))
      iec_screw_positions(nop) let(
        $iec_screw = screw
      ) children();

  } else if ($this_verb==FL_MOUNT)
    assert(is_num(thick)&&thick>=0)
    iec_assembly(nop, thick);
  // no final else: unsupported verbs are rejected by fl_vmanage{}

iec = let(
  nop     = IEC_inlet,
  w       = iec_width(nop),
  h       = iec_flange_h(nop),
  spades  = iec_spades(nop)
) [
  fl_native(value=true),
  fl_bb_corners(value=[[-w/2,-h/2,-iec_depth(nop)-spades[0][1]],[+w/2,+h/2,+iec_flange_t(nop)+iec_bezel_t(nop)]]),
  fl_nopSCADlib(value=nop),
  fl_screw(value=iec_screw(nop)),
  fl_engine(value="iec"),
  fl_supportedVerbs(value=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_DRILL,FL_LAYOUT,FL_MOUNT]),
];

fl_test_echoSupportedVerbs([iec]);
fl_vmanage(fl_test_selectedVerbs(iec),iec,octant=octant,direction=direction)
  engine(thick=T)
    fl_cylinder(h=10,r=screw_radius($iec_screw),octant=-Z);
