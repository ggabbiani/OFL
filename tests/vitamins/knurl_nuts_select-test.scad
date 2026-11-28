/*
 * Knurl nut (aka brass inserts) select() test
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
include <../../lib/OFL/vitamins/knurl_nuts.scad>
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
// nominal
echo("nominal==3:")
let(
  result = fl_knut_select(nominal=3)
) for(knut=result) let(
  nominal = fl_nominal(knut)
) assert(nominal==3) echo(str(fl_name(knut),": ",nominal));

echo("nominal≠3:")
let(
  result = fl_knut_select(nominal=["≠",3])
) for(knut=result) let(
  nominal = fl_nominal(knut)
) assert(nominal!=3) echo(str(fl_name(knut),": ",nominal));

echo("nominal>3:")
let(
  result = fl_knut_select(nominal=[">",3])
) for(knut=result) let(
  nominal = fl_nominal(knut)
) assert(nominal>3) echo(str(fl_name(knut),": ",nominal));

echo("nominal≥3:")
let(
  result = fl_knut_select(nominal=["≥",3])
) for(knut=result) let(
  nominal = fl_nominal(knut)
) assert(nominal>=3) echo(str(fl_name(knut),": ",nominal));

echo("nominal<3:")
let(
  result = fl_knut_select(nominal=["<",3])
) for(knut=result) let(
  nominal = fl_nominal(knut)
) assert(nominal<3) echo(str(fl_name(knut),": ",nominal));

echo("nominal≤3:")
let(
  result = fl_knut_select(nominal=["≤",3])
) for(knut=result) let(
  nominal = fl_nominal(knut)
) assert(nominal<=3) echo(str(fl_name(knut),": ",nominal));

// thread
echo("thread=='linear':")
let(
  result = fl_knut_select(thread="linear")
) for(knut=result) let(
  thread = fl_knut_thread(knut)
) assert(thread=="linear") echo(str(fl_name(knut),": ",thread));

echo("thread≠'linear':")
let(
  result = fl_knut_select(thread=["≠","linear"])
) for(knut=result) let(
  thread = fl_knut_thread(knut)
) assert(thread!="linear") echo(str(fl_name(knut),": ",thread));

// length
echo("length==4:")
let(
  result = fl_knut_select(length=4)
) for(knut=result) let(
  length = fl_thick(knut)
) assert(length==4) echo(str(fl_name(knut),": ",length));

echo("length≠4:")
let(
  result = fl_knut_select(length=["≠",4])
) for(knut=result) let(
  length = fl_thick(knut)
) assert(length!=4) echo(str(fl_name(knut),": ",length));

echo("length>4:")
let(
  result = fl_knut_select(length=[">",4])
) for(knut=result) let(
  length = fl_thick(knut)
) assert(length>4) echo(str(fl_name(knut),": ",length));

echo("length≥4:")
let(
  result = fl_knut_select(length=["≥",4])
) for(knut=result) let(
  length = fl_thick(knut)
) assert(length>=4) echo(str(fl_name(knut),": ",length));

echo("length<4:")
let(
  result = fl_knut_select(length=["<",4])
) for(knut=result) let(
  length = fl_thick(knut)
) assert(length<4) echo(str(fl_name(knut),": ",length));

echo("length≤4:")
let(
  result = fl_knut_select(length=["≤",4])
) for(knut=result) let(
  length = fl_thick(knut)
) assert(length<=4) echo(str(fl_name(knut),": ",length));
