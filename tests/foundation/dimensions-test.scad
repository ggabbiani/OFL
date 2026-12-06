/*
 * Dimension lines test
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
include <../../lib/OFL/foundation/dimensions.scad>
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
// adds a bounding box containing the object
$FL_BBOX      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

//**** TAB_Placement ***********************************************************


//**** TAB_Direction ***********************************************************


//**** TAB_Dimensions **********************************************************
/* [Dimension Lines] */
VIEW_TYPE     = "other";    // [other,right,top,bottom,left]
DIM_MODE      = "full";     // [full,label,value,silent]
DIM_GAP       = 1;          // [1:.1:10]
DIM_W         = 0.1;        // [0.1:0.1:1]

//**** TAB_TEST ****************************************************************


/* [Hidden] */

//**** TEST_PROLOGUE ***********************************************************
$dbg_Assert     = DEBUG_ASSERTIONS;
$dbg_Dimensions = DEBUG_DIMENSIONS;
$dbg_Color      = DEBUG_COLOR;
$dbg_Components = DEBUG_COMPONENTS[0]=="none" ? undef : DEBUG_COMPONENTS;
$dbg_Labels     = DEBUG_LABELS;
$dbg_Symbols    = DEBUG_SYMBOLS;

fl_status();

// end of automatically generated code
// not an object: supported verbs are explicitly passed
supported = [FL_ADD,FL_BBOX];
fl_test_echoSupportedVerbs(supported=supported);

d       = 4;
h       = 10;
cyl     = fl_cylinder_defaults(h=h,d=d);

dim_r = fl_Dimension(value=d/2,  label="r");
dim_d = fl_Dimension(value=d,    label="d");
dim_h = fl_Dimension(value=h,    label="h");

$vpr = fl_view(VIEW_TYPE);

// the measured object is left out during the per-verb check, being always
// present it would hide any missing dimension geometry
if (is_undef($test_verb))
  fl_cylinder(h=h,d=d,$fn=100,$FL_ADD="ON");

if (fl_dbg_dimensions()) {
  fl_dimension(fl_test_selectedVerbs(supported=supported),dim_r,
    view="top",
    gap=DIM_GAP,
    align="positive",
    object=cyl,
    distr="h+",
    line_width=DIM_W,
    mode=DIM_MODE
  ) fl_dimension(fl_test_selectedVerbs(supported=supported),geometry=dim_d,align="centered")
      fl_dimension(fl_test_selectedVerbs(supported=supported),geometry=dim_d,align=-1.5);

  fl_dimension(fl_test_selectedVerbs(supported=supported),dim_h,
    view="right",
    gap=DIM_GAP,
    align="positive",
    object=cyl,
    distr="h+",
    line_width=DIM_W,
    mode=DIM_MODE
  );

  fl_dimension(fl_test_selectedVerbs(supported=supported),dim_r,
    view="right",
    gap=DIM_GAP,
    align="positive",
    object=cyl,
    distr="v+",
    line_width=DIM_W,
    mode=DIM_MODE
  );
}
