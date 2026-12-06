/*
 * 2d square test
 *
 * NOTE: this file is generated automatically from 'template-2d.scad', any
 * change will be lost.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

// **** TEST_INCLUDES *********************************************************
include <../../lib/OFL/foundation/core.scad>

use <../../lib/OFL/foundation/2d-engine.scad>
use <../../lib/OFL/foundation/test-engine.scad>
// **** TAB_PARAMETERS ********************************************************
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
// **** TAB_Debug *************************************************************
/* [Debug] */

DEBUG_ASSERTIONS  = false;
DEBUG_COMPONENTS  = ["none"];
DEBUG_COLOR       = false;
DEBUG_DIMENSIONS  = false;
DEBUG_LABELS      = false;
DEBUG_SYMBOLS     = false;
// **** TAB_Verbs *************************************************************
/* [Supported verbs] */

// adds shapes to scene.
$FL_ADD   = "ON";   // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds local reference axes
$FL_AXES  = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds a bounding box containing the object
$FL_BBOX  = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// **** TAB_Placement *********************************************************
/* [2D Placement] */

X_PLACE = "undef";  // [undef,-1,0,+1]
Y_PLACE = "undef";  // [undef,-1,0,+1]
// **** TAB_TEST **************************************************************
/* [Square] */

// primitive used
MODE      = "square";  // [frame, square]

// overall size of the rectangle
SIZE      = [15,10];
// Quadrant I [x radius,y radius]
CORNER_0  = [6,3];
// Quadrant II [x radius,y radius]
CORNER_1  = [2,2];
// Quadrant III [x radius,y radius]
CORNER_2  = [3,6];
// Quadrant IV [x radius,y radius]
CORNER_3  = [0,0];

// frame thickness
T = 2.5;  // [0.1:0.1:5]
/* [Hidden] */
// **** TEST_PROLOGUE *********************************************************
$dbg_Assert     = DEBUG_ASSERTIONS;
$dbg_Dimensions = DEBUG_DIMENSIONS;
$dbg_Color      = DEBUG_COLOR;
$dbg_Components = DEBUG_COMPONENTS[0]=="none" ? undef : DEBUG_COMPONENTS;
$dbg_Labels     = DEBUG_LABELS;
$dbg_Symbols    = DEBUG_SYMBOLS;

quadrant    = fl_parm_Quadrant(X_PLACE,Y_PLACE);

fl_status();
// **** end of automatically generated code ***********************************
supported = [FL_ADD,FL_AXES,FL_BBOX];
verbs     = fl_test_selectedVerbs(supported=supported);
fl_test_echoSupportedVerbs(supported=supported);
corners  = [CORNER_0,CORNER_1,CORNER_2,CORNER_3];

if (MODE=="square") fl_square(verbs,size=SIZE,corners=corners,quadrant=quadrant);
else fl_2d_frame(verbs,size=SIZE,corners=corners,thick=T,quadrant=quadrant);
