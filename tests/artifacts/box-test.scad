/*
 * Box artifact test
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
include <../../lib/OFL/artifacts/box.scad>

use <../../lib/OFL/foundation/2d-engine.scad>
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
// layout of predefined auxiliary shapes (like predefined screws)
$FL_ASSEMBLY  = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds local reference axes
$FL_AXES      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds a bounding box containing the object
$FL_BBOX      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of user passed accessories (like alternative screws)
$FL_LAYOUT    = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// mount shape through predefined screws
$FL_MOUNT     = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds a box representing the payload of the shape
$FL_PAYLOAD   = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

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
/* [Box] */

PARTS           = "all";    // [all,upper,lower]
// external dimensions
XSIZE           = [100,60,40];
// internal payload size
ISIZE           = [100,60,40];
// internal bounding box low corner
PLOAD_0         = [0,0,0];
// internal bounding box high corner
PLOAD_1         = [100,60,40];
// select the input to use
SIZE_BY         = "XSIZE";  // [XSIZE,ISIZE,PLOAD]
// sheet thickness
THICK           = 2.5;
// fold internal radius (square if undef)
RADIUS          = 1.1;

// gap between upper and lower parts
CLEARANCE       = 0.3;  // [0:0.1:1]
// upper side color
MATERIAL_UPPER  = "DodgerBlue"; // [DodgerBlue,Blue,OrangeRed,SteelBlue]
// lower side color
MATERIAL_LOWER  = "SteelBlue";  // [DodgerBlue,Blue,OrangeRed,SteelBlue]
FILLET          = true;

/* [Layout] */

LAY_NATIVE  = true;
LAY_OCTANT  = [0,0,0];  // [-1:+1]

/* [Fixings] */

// Knurl nut thread type
FAST_TYPE  = "linear"; // [linear,spiral]
// Knurl nut screw nominal ⌀
FAST_NOMINAL = 3;  // [2,3,4,5,6,8]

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
lay_octant  = LAY_NATIVE  ? undef : LAY_OCTANT;

box = fl_Box(
  xsize=SIZE_BY=="XSIZE"?XSIZE:undef,
  isize=SIZE_BY=="ISIZE"?ISIZE:undef,
  pload=SIZE_BY=="PLOAD"?[PLOAD_0,PLOAD_1]:undef,
  thick=THICK,
  radius=RADIUS?RADIUS:undef,
  fillet=FILLET,
  fastenings=[FAST_TYPE,FAST_NOMINAL]
);

fl_test_echoSupportedVerbs([box]);
fl_box(fl_test_selectedVerbs(box),box,
  parts=PARTS,
  material_upper=MATERIAL_UPPER,
  material_lower=MATERIAL_LOWER,
  lay_octant=lay_octant,
  octant=octant,direction=direction,
  $fl_clearance=CLEARANCE
) fl_sphere(FL_AXES,r=10,$FL_AXES="ON");
