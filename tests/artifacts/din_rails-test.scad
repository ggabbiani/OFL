/*
 * din_rails test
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
include <../../lib/OFL/artifacts/din_rails.scad>
include <../../lib/OFL/vitamins/screw.scad>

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
// adds local reference axes
$FL_AXES      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds a bounding box containing the object
$FL_BBOX      = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of predefined cutout shapes (+X,-X,+Y,-Y,+Z,-Z)
$FL_CUTOUT    = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds a footprint to scene, usually a simplified FL_ADD
$FL_FOOTPRINT = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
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
/* [Dimension Lines] */
VIEW_TYPE     = "other";    // [other,right,top,bottom,left,front,back]
DIM_MODE      = "full";     // [full,label,value,silent]

//**** TAB_TEST ****************************************************************
/* [DIN rails] */

SHOW    = "ALL";  // [ALL, TS15, TS35, TS35D]
LENGTH  = 50;    // [0:100]
PUNCH   = false;
// used during FL_CUTOUT and FL_FOOTPRINT
TOLERANCE   = 0;  // [0:0.1:5]
// thickness for FL_CUTOUT
CO_T  = 2.5;          // [0:0.5:5]
// translation applied to cutout
CO_DRIFT = 0; // [-100:0.5:100]
// list of cutout directions or "undef" for preferred directions only
CO_DIRECTION  = ["±Z"];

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
$vpr          = fl_view(VIEW_TYPE);
$dim_mode     = DIM_MODE;
$fl_thickness = $FL_CUTOUT!="OFF" ? CO_T       : undef;
$fl_tolerance = $FL_CUTOUT!="OFF" || $FL_FOOTPRINT!="OFF" ? TOLERANCE  : undef;
drift         = $FL_CUTOUT!="OFF" ? CO_DRIFT   : undef;
co_direction  = CO_DIRECTION=="undef" ? undef : fl_3d_AxisList(CO_DIRECTION);

// target object(s)
single  = fl_switch(SHOW,fl_list_pack(fl_inv_names(FL_DIN_TS_INV),FL_DIN_RAIL_INV));
targets = single ? [single(LENGTH,PUNCH)] : [for(constructor=FL_DIN_RAIL_INV) constructor(LENGTH,PUNCH)];

// supported verbs depend on the rail punch (see fl_DIN_Rail()): «supported»
// is their union, while every rail is passed only its own verbs plus FL_AXES
// that is always implemented by the library
supported = [for(v=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT,FL_LAYOUT,FL_MOUNT])
  if ([for(t=targets) if (fl_isSet(v,fl_supportedVerbs(t))) t]) v];

// **** BEGIN per-verb geometry check (see bin/make-test.py) *******************
// make-test.py executes alone every verb echoed in TEST_SUPPORTED_VERBS,
// checking that it produces geometry: when TEST_VERB is set (by make-test.py
// only) just that verb is executed, otherwise the verbs of every rail are
// those selected through the customizer.
TEST_VERB   = undef;
echo(TEST_SUPPORTED_VERBS=[for(v=supported) fl_split(v)[0]]);
function test_verbs(rail) = let(own=fl_supportedVerbs(rail))
  TEST_VERB ? [for(v=own) if (fl_split(v)[0]==TEST_VERB) v] : fl_verbList([FL_AXES,each own]);
// **** END per-verb geometry check ********************************************

// FL_LAYOUT and FL_MOUNT child: the rail doesn't know the right screw, so the
// caller chooses it (here a cap screw fitting the slot) passing a 5mm panel
module rail_screw() let(
  nop = $hole_d<5 ? M4_cap_screw : M6_cap_screw
) if ($this_verb==FL_MOUNT)
    fl_screw(type=fl_Screw(nop,longer_than=$hole_depth+5),direction=$hole_direction);
  else
    fl_color("green") fl_cylinder(h=$hole_depth,r=screw_radius(nop),direction=$hole_direction,octant=-Z);

if (single) {
  fl_DIN_rail(test_verbs(targets[0]),targets[0],cut_dirs=co_direction,cut_drift=drift,octant=octant,direction=direction)
    rail_screw();
} else {
  fl_layout(axis=+X,gap=3,types=targets,$FL_LAYOUT="ON")
    fl_DIN_rail(test_verbs(targets[$i]),targets[$i],cut_dirs=co_direction,cut_drift=drift,octant=octant,direction=direction)
      rail_screw();
}
