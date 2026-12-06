/*
 * Tube test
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
include <../../lib/OFL/foundation/3d-engine.scad>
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
// adds a footprint to scene, usually a simplified FL_ADD
$FL_FOOTPRINT = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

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
/* [Tube] */

A = 5;    // [0:10]
B = 5;    // [0:10]
H = 10;   // [0:10]
T = 2.5;  // [0:0.1:10]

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
supported = [FL_ADD,FL_AXES,FL_BBOX,FL_FOOTPRINT];
verbs     = fl_test_selectedVerbs(supported=supported);
fl_test_echoSupportedVerbs(supported=supported);

fl_tube(verbs,base=[A,B],h=H,thick=T,direction=direction,octant=octant);
