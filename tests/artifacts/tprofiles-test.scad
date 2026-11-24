/*
 * T-slot structural framing tests.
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
include <../../lib/OFL/artifacts/t-nut.scad>
include <../../lib/OFL/artifacts/t-profiles.scad>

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
// adds a footprint to scene, usually a simplified FL_ADD
$FL_FOOTPRINT = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
// layout of user passed accessories (like alternative screws)
$FL_LAYOUT    = "OFF";  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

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
/* [T Profile] */

PROFILE     = "E1515"; // [E1515,E2020,E2020t,E2040,E2060,E2080,E3030,E3060,E4040,E4040t,E4080]
LENGTH      = 50;
CORNER_HOLE = false;
TOLERANCE   = 0.1;  // [0:0.1:1]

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
xsec  = fl_switch(PROFILE,[
  ["E1515"  ,FL_TSP_E1515   ],
  ["E2020"  ,FL_TSP_E2020   ],
  ["E2020t" ,FL_TSP_E2020t  ],
  ["E2040"  ,FL_TSP_E2040   ],
  ["E2060"  ,FL_TSP_E2060   ],
  ["E2080"  ,FL_TSP_E2080   ],
  ["E3030"  ,FL_TSP_E3030   ],
  ["E3060"  ,FL_TSP_E3060   ],
  ["E4040"  ,FL_TSP_E4040   ],
  ["E4040t" ,FL_TSP_E4040t  ],
  ["E4080"  ,FL_TSP_E4080   ]
]);

profile = fl_tsp_TProfile(xsec,LENGTH,CORNER_HOLE);

// verbs supported by the profile (see fl_supportedVerbs()), plus FL_AXES that
// is always implemented by the library
supported = fl_supportedVerbs(profile);
verbs     = fl_verbList([FL_AXES,each supported]);

// **** BEGIN per-verb geometry check (see bin/make-test.py) *******************
// make-test.py executes alone every verb echoed in TEST_SUPPORTED_VERBS,
// checking that it produces geometry: when TEST_VERB is set (by make-test.py
// only) just that verb is executed, otherwise «test_verbs» is equal to «verbs».
TEST_VERB   = undef;
echo(TEST_SUPPORTED_VERBS=[for(v=supported) fl_split(v)[0]]);
test_verbs  = TEST_VERB ? [for(v=supported) if (fl_split(v)[0]==TEST_VERB) v] : verbs;
// **** END per-verb geometry check ********************************************

// FL_LAYOUT child: a t-nut on every layout surface
fl_tProfile(test_verbs,profile,lay_surface=[+X],direction=direction,octant=octant,$fl_tolerance=TOLERANCE)
  echo($tsp_size=$tsp_size,$tsp_tabT=$tsp_tabT)
  translate(-X($tsp_tabT))
    fl_tnut(type=FL_TNUT_M5_CS,octant=[undef,undef,0],direction=[Z,-90],$FL_ADD=$FL_LAYOUT);
