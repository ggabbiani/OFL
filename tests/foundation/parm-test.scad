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
// **** clearance: scalar canonical form, default ignored *********************
let(
  $fl_clearance = 0.3,
  result        = fl_canonicalClearance(-1)
) assert(result==0.3,result);

// **** canonical forms: «undef» kept when not set ****************************
let(
  $fl_tolerance = undef,
  result        = fl_canonicalTolerance()
) assert(is_undef(result),result);

let(
  $fl_tolerance = "undef",
  result        = fl_canonicalTolerance()
) assert(is_undef(result),result);

let(
  $fl_thickness = undef,
  result        = fl_canonicalThickness()
) assert(is_undef(result),result);

let(
  $fl_clearance = undef,
  result        = fl_canonicalClearance()
) assert(is_undef(result),result);

// **** tolerance: normalization to full semi-axis list ***********************
let(
  $fl_tolerance = 0.2,
  result        = fl_canonicalTolerance(-1)
) assert(result==[[.2,.2],[.2,.2],[.2,.2]],result);

let(
  $fl_tolerance = "±x=0.5,±y=0.5,-z=1,+z=2",
  result        = fl_canonicalTolerance()
) assert(result==[[.5,.5],[.5,.5],[1,2]],result);

let(
  $fl_tolerance = undef,
  result        = fl_canonicalTolerance(.4)
) assert(result==[[.4,.4],[.4,.4],[.4,.4]],result);

// **** single value list as a shortcut for a pair of equal values ************
let(
  $fl_tolerance = [[.5],[.5],[1,2]],
  result        = fl_canonicalTolerance()
) assert(result==[[.5,.5],[.5,.5],[1,2]],result)
  assert(fl_tolerance([0,-1,0])==.5 && fl_tolerance([0,0,1])==2);

let(
  $fl_thickness = [[7],[7],[7]],
  result        = fl_canonicalThickness()
) assert(result==[[7,7],[7,7],[7,7]],result) assert(fl_thickness()==7);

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
  result        = fl_canonicalThickness(0)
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

// **** helpers without axis: conversion to scalar ****************************
let(
  $fl_thickness = [[7,7],[7,7],[7,7]]
) assert(fl_thickness()==7);

let(
  $fl_tolerance = "±x=0.2,±y=0.2,±z=0.2"
) assert(fl_tolerance()==0.2);

// **** tolerance: semi-axis getter *******************************************
let(
  $fl_tolerance = [[0,1],[2,3],[4,5]]
) assert(fl_tolerance([-1,0,0])==0 && fl_tolerance([0,1,0])==3 && fl_tolerance([0,0,-1])==4);

// **** helpers on scalar or not set values ***********************************
let(
  $fl_thickness = undef
) assert(fl_thickness()==0 && fl_thickness([0,0,1],default=.4)==.4);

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
