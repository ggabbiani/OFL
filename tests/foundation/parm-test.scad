/*
 * parameter context getters test file
 *
 * NOTE: this file is generated automatically from 'template-nogui.scad', any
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
// **** TAB_Debug *************************************************************
/* [Debug] */

// -2⇒none, -1⇒all, [0..)⇒max depth allowed
$FL_TRACES        = -2;     // [-2:10]
DEBUG_ASSERTIONS  = false;
DEBUG_COMPONENTS  = ["none"];
DEBUG_COLOR       = false;
DEBUG_DIMENSIONS  = false;
DEBUG_LABELS      = false;
DEBUG_SYMBOLS     = false;
// **** TEST_PROLOGUE *********************************************************
$dbg_Assert     = DEBUG_ASSERTIONS;
$dbg_Dimensions = DEBUG_DIMENSIONS;
$dbg_Color      = DEBUG_COLOR;
$dbg_Components = DEBUG_COMPONENTS[0]=="none" ? undef : DEBUG_COMPONENTS;
$dbg_Labels     = DEBUG_LABELS;
$dbg_Symbols    = DEBUG_SYMBOLS;

fl_status();
// end of automatically generated code
// **** clearance and tolerance: scalar value, default ignored ****************
let(
  $fl_tolerance = 0.2,
  result        = fl_canonicalTolerance(-1)
) assert(result==0.2,result);

let(
  $fl_clearance = 0.3,
  result        = fl_canonicalClearance(-1)
) assert(result==0.3,result);

// **** clearance and tolerance: undefined value, default used ****************
let(
  $fl_tolerance = undef,
  result        = fl_canonicalTolerance(.4)
) assert(result==.4,result);

let(
  $fl_tolerance = undef,
  result        = fl_canonicalTolerance()
) assert(result==0,result);

let(
  $fl_clearance = undef,
  result        = fl_canonicalClearance()
) assert(is_undef(result),result);

// **** thickness: normalization to full semi-axis list ***********************
let(
  $fl_thickness = 2,
  result        = fl_canonicalThickness()
) assert(result==[[2,2],[2,2],[2,2]],result);

let(
  $fl_thickness = [[0,1],[2,3],[4,5]],
  result        = fl_canonicalThickness(-1)
) assert(result==[[0,1],[2,3],[4,5]],result);

let(
  $fl_thickness = undef,
  result        = fl_canonicalThickness()
) assert(result==[[0,0],[0,0],[0,0]],result);

let(
  $fl_thickness = undef,
  result        = fl_canonicalThickness([[1,2],[3,4],[5,6]])
) assert(result==[[1,2],[3,4],[5,6]],result);

// **** thickness: semi-axis getter *******************************************
let(
  $fl_thickness = [[0,1],[2,3],[4,5]]
) assert(fl_thickness([-1,0,0])==0 && fl_thickness([0,1,0])==3 && fl_thickness([0,0,-1])==4);

let(
  $fl_thickness = 7
) assert(fl_thickness([0,0,1])==7);

// **** tolerance and clearance helpers: axis ignored while scalar ************
let(
  $fl_tolerance = 0.2
) assert(fl_tolerance([0,0,1])==0.2 && fl_tolerance()==0.2);

let(
  $fl_tolerance = undef
) assert(fl_tolerance()==0 && fl_tolerance(default=.4)==.4);

let(
  $fl_clearance = 0.3
) assert(fl_clearance([1,0,0])==0.3 && fl_clearance()==0.3);

let(
  $fl_clearance = undef
) assert(fl_clearance()==0 && fl_clearance(default=.5)==.5 && is_undef(fl_canonicalClearance()));
