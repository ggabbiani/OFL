/*
 * Sheet bending test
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
include <../../lib/OFL/foundation/grid.scad>
include <../../lib/OFL/foundation/util.scad>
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
$FL_ADD   = "ON";   // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds local reference axes
$FL_AXES  = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// adds a bounding box containing the object
$FL_BBOX  = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

//**** TAB_Placement ***********************************************************


//**** TAB_Direction ***********************************************************


//**** TAB_Dimensions **********************************************************


//**** TAB_TEST ****************************************************************
/* [grid] */
MODE        = "sheet";  // [sheet,bent,both]
// folding thickness
T           = 0.5;  // [0.1:0.1:1]
// inter drill shape distance
DELTA       = 1.60;
// drill shape diameter
D           = 4.4;
// hole edge number for grid 1
EDGES_1 = 50; // [3:1:50]
// drill rotation about +Z on grid 1
ROT_1   = 0;  // [0:360]
// hole edge number for grid 2
EDGES_2 = 50; // [3:1:50]
// drill rotation about +Z on grid 2
ROT_2    = 0; // [0:360]

/* [Hidden] */

//**** TEST_PROLOGUE ***********************************************************
fl_status();

// end of automatically generated code
supported = [FL_ADD,FL_AXES,FL_BBOX];
verbs     = fl_test_selectedVerbs(supported=supported);
fl_test_echoSupportedVerbs(supported=supported);

size = [51,62.5,28];

surfaces=[
  [-FL_X,[size.z, size.y, T]],
  [+FL_Z,[size.x, size.y, T]],
  [+FL_Y,[size.x, size.z, T]],
  [-FL_Y,[size.x, 9,      T]],
  [+FL_X,[size.z, size.y, T]],
  [-FL_Z,[size.x, size.y, T]],
];

shift = D + DELTA;
folding = fl_folding(faces=surfaces);

// for(oct=[-Z-X,+Z+X]) translate(10*[oct.x,0,0])
  // fl_bend(verbs,type=folding,flat=oct==-Z-X,octant=oct,

module test() {
  if (MODE=="both")
    for($octant=[-X+Y+Z,+X+Y+Z]) translate(40*[$octant.x,0,0])
      let($flat=$octant==+X+Y+Z) children();
  else
    let(
      $flat   = MODE=="sheet",
      $octant = MODE=="sheet" ? undef : +Y+Z
    ) children();
  }

test()
  fl_bend(verbs,type=folding,flat=$flat,octant=$octant)
    // bending algorithm requires a 3d shape
    linear_extrude(fl_bb_size($bend_sheet).z)
      // grid algorithm operates on 2d surfaces
      difference() {
        // 2d surface fitting the calculated $bend_sheet size
        fl_bb_add(fl_bb_corners($bend_sheet),mode="2d");
        // grid on face 4 (normal +Y) and part of face 1 (normal +Z)
        if (search($bend_fid,[4,1])) fl_grid_layout(
          origin  = [0,D],
          r_step  = shift,
          // bounding box C-M
          bbox    = [$bend_C,$bend_M] + [[shift,-shift],-[5,9]],
          clip    = false
        ) rotate(ROT_2,Z) fl_circle(d=D,$fn=EDGES_2);
        // grid on face 0,1 (normal -X and +Z)
        if (search($bend_fid,[0,1])) fl_grid_layout(
          origin=[2*shift,1.5*shift],
          r_step  = shift,
          // bounding box A-F
          bbox    = [$bend_A,$bend_F] + [[1,5],-[5,3]],
          clip    = false
        ) rotate(ROT_1,Z) fl_circle(d=D,$fn=EDGES_1);
      }
