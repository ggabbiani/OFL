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

//**** TAB_PARAMETERS **********************************************************
// number of segments
$fn            = 50;           // [3:100]
// When true, disables PREVIEW corrections like FL_EPS
$FL_RENDER     = false;
// Default color for printable items (i.e. artifacts)
$fl_filament   = "DodgerBlue"; // [DodgerBlue,Blue,OrangeRed,SteelBlue]
// When false polyRound() is disabled
$fl_polyround  = true;

//**** TAB_Debug ***************************************************************
/* [Debug] */

// -2⇒none, -1⇒all, [0..)⇒max depth allowed
$FL_TRACES        = -2;     // [-2:10]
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
// verbs supported by fl_dimension{}: being its object built internally, they
// can't be read through fl_supportedVerbs() and are listed here
supported = [FL_ADD,FL_BBOX];
verbs     = fl_verbList(supported);

// **** BEGIN per-verb geometry check (see bin/make-test.py) *******************
// make-test.py executes alone every verb echoed in TEST_SUPPORTED_VERBS,
// checking that it produces geometry: when TEST_VERB is set (by make-test.py
// only) just that verb is executed, otherwise «test_verbs» is equal to «verbs».
TEST_VERB   = undef;
echo(TEST_SUPPORTED_VERBS=[for(v=supported) fl_split(v)[0]]);
test_verbs  = TEST_VERB ? [for(v=supported) if (fl_split(v)[0]==TEST_VERB) v] : verbs;
// **** END per-verb geometry check ********************************************

d       = 4;
h       = 10;
cyl     = fl_cylinder_defaults(h=h,d=d);

dim_r = fl_Dimension(value=d/2,  label="r");
dim_d = fl_Dimension(value=d,    label="d");
dim_h = fl_Dimension(value=h,    label="h");

$vpr = fl_view(VIEW_TYPE);

// the measured object is left out during the per-verb check, being always
// present it would hide any missing dimension geometry
if (!TEST_VERB)
  fl_cylinder(h=h,d=d,$fn=100,$FL_ADD="ON");

if (fl_dbg_dimensions()) {
  fl_dimension(test_verbs,dim_r,
    view="top",
    gap=DIM_GAP,
    align="positive",
    object=cyl,
    distr="h+",
    line_width=DIM_W,
    mode=DIM_MODE
  ) fl_dimension(test_verbs,geometry=dim_d,align="centered")
      fl_dimension(test_verbs,geometry=dim_d,align=-1.5);

  fl_dimension(test_verbs,dim_h,
    view="right",
    gap=DIM_GAP,
    align="positive",
    object=cyl,
    distr="h+",
    line_width=DIM_W,
    mode=DIM_MODE
  );

  fl_dimension(test_verbs,dim_r,
    view="right",
    gap=DIM_GAP,
    align="positive",
    object=cyl,
    distr="v+",
    line_width=DIM_W,
    mode=DIM_MODE
  );
}
