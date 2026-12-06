/*
 * PSU test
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
include <../../lib/OFL/vitamins/psus.scad>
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
$FL_CUTOUT    = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of predefined drill shapes (like holes with predefined screw diameter)
$FL_DRILL     = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of user passed accessories (like alternative screws)
$FL_LAYOUT    = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// mount shape through predefined screws
$FL_MOUNT     = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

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
/* [PSU] */

SHOW        = "ALL"; // [ALL, FL_PSU_MeanWell_RS_25_5, FL_PSU_MeanWell_RS_15_5]
// wall thickness on X semi-axes (-X,+X)
T_x   = [2.5,2.5];  // [0:0.1:10]
// wall thickness on Y semi-axes (-Y,+Y)
T_y   = [2.5,2.5];  // [0:0.1:10]
// wall thickness on Z semi-axes (-Z,+Z)
T_z   = [2.5,2.5];  // [0:0.1:10]

// layout direction
LAY_DIRECTION  = ["-Z","+X","+Y"];

/* [Cutout] */

// tolerance used during FL_CUTOUT
CO_TOLERANCE  = 0;        // [0:0.1:5]
// translation applied to cutout
CO_DRIFT      = 0;        // [-5:0.5:5]
CO_DIRECTION  = ["-Y"];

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
// thickness list built from customizer values
T     = [T_x,T_y,T_z];

// target object(s)
single  = SHOW=="FL_PSU_MeanWell_RS_25_5"  ? FL_PSU_MeanWell_RS_25_5
        : SHOW=="FL_PSU_MeanWell_RS_15_5"  ? FL_PSU_MeanWell_RS_15_5
        : undef;
lay_dir = fl_3d_AxisList(LAY_DIRECTION);
co_dirs = fl_3d_AxisList(CO_DIRECTION);

if (single) {
  fl_test_echoSupportedVerbs([single]);
  do_test(single);
} else {
  fl_test_echoSupportedVerbs(FL_PSU_INV);
  // $FL_LAYOUT is forced "ON" for fl_layout{}, the original value is restored
  // for the psus
  $cache = $FL_LAYOUT;
  fl_layout(FL_LAYOUT,axis=+X,gap=20,types=FL_PSU_INV,$FL_LAYOUT="ON")
    do_test($lay_item,$FL_LAYOUT=$cache);
}

module do_test(psu)
  fl_psu(fl_test_selectedVerbs(psu),psu,lay_direction=lay_dir,octant=octant,direction=direction,
    cut_dirs=co_dirs,cut_drift=CO_DRIFT,$fl_thickness=T,$fl_tolerance=CO_TOLERANCE
  )
    // FL_LAYOUT child: a disc on each hole
    fl_color("green") fl_cylinder(d=$hole_d,h=1,octant=+Z,direction=[$hole_n,0]);
