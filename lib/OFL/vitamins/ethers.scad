/*!
 * Ethernet.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

use     <../../ext/NopSCADlib/vitamins/pcb.scad>

include <../foundation/unsafe_defs.scad>

use <../foundation/2d-engine.scad>
use <../foundation/3d-engine.scad>
use <../foundation/bbox-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>
use <../foundation/util.scad>

//! ethernet namespace
FL_ETHER_NS = "ether";

//*****************************************************************************
// Ethernet properties
// when invoked by «type» parameter act as getters
// when invoked by «value» parameter act as property constructors
function fl_ether_Zoffset(type,value) = fl_optProperty(type,"ether/Z offset for SM ethernet",value,0);

//! value of the internally inserted part of an RJ45 plug
FL_ETHER_PLUG_L   = 8.5;
//! part of a surface mount ethernet socket length is reserved for the external frame
FL_ETHER_FRAME_T  = 1.5;
//! a surface mount ethernet socket is partially embedded on PCB
FL_ETHER_Z_OFFSET = 5;

FL_ETHER_RJ45 = let(
  // overall dimensions
  l=21,w=16,h=13.5
) fl_Object(
  [[-l/2,-w/2,0],[+l/2,+w/2,h]],
  name            = "RJ45",
  engine          = str(FL_ETHER_NS,"/NopSCADlib"),
  supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
  others          = [
    fl_preferredCutouts(value=[+X]),
  ]
);

FL_ETHER_RJ45_SM = let(
  // overall dimensions
  l=12.6,w=17.4,h=11.5
) fl_Object(
  [[-l+FL_ETHER_FRAME_T,-w/2,-FL_ETHER_Z_OFFSET],+[FL_ETHER_FRAME_T,w/2,h-FL_ETHER_Z_OFFSET]],
  name            = "RJ45 SLIM",
  engine          = str(FL_ETHER_NS,"/native"),
  supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
  others          = [
    fl_preferredCutouts(value=[+X]),
    fl_dxf(value="vitamins/ether-slim.dxf"),
  ]
);

FL_ETHER_INV = fl_Inventory([
  FL_ETHER_RJ45,
  FL_ETHER_RJ45_SM
]);

/*!
 * Ethernet engine.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                          |
 * | ------------- | --------- | ---------------------------------------------------- |
 * | $fl_thickness | Parameter | Used during FL_CUTOUT (see also fl_canonicalThickness()) |
 * | $fl_tolerance | Parameter | Used during FL_CUTOUT (see fl_canonicalTolerance())      |
 */
module fl_ether(
  //! supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT, FL_FOOTPRINT (see fl_supportedVerbs())
  verbs       = FL_ADD,
  type,
  //! translation applied to cutout (default 0)
  cut_drift=0,
  /*!
   * Cutout direction list in floating semi-axis list (see also
   * fl_tt_isAxisList()).
   *
   * **NOTE:** defaults to fl_preferredCutouts() when undef (so all the preferred cutout
   * directions are included)
   *
   * Example 1:
   *
   *     cut_dirs=[+X,+Z]
   *
   * in this case the ethernet plug will perform a cutout along +X (since +Z is
   * not supported).
   *
   * Example 2:
   *
   *     cut_dirs=undef
   *
   * in this case the ethernet plug will perform a cutout along +X (the
   * supported cutout direction).
   *
   * Example 3:
   *
   *     cut_dirs=[]
   *
   * in this case the ethernet plug will not perform any cutout.
   *
   */
  cut_dirs,
  //! when undef native positioning is used
  octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction
) {
  assert(is_list(verbs)||is_string(verbs),verbs);
  assert(type!=undef);

  plug_l      = FL_ETHER_PLUG_L;
  zoff        = FL_ETHER_Z_OFFSET;
  engine      = fl_engine(type);
  dxf         = engine==str(FL_ETHER_NS,"/native") ? fl_dxf(type) : undef;
  cut_dirs    = fl_cut_dirs(cut_dirs,type);

  module do_footprint() {
    if (engine==str(FL_ETHER_NS,"/NopSCADlib")) fl_bb_add($this_bbox);
    else
      translate(X(-$this_size.x+FL_ETHER_FRAME_T)-Z(zoff))
        fl_linear_extrude(direction=[X,90],length=$this_size.x) {
          fl_importDxf(dxf,"body");
          fl_importDxf(dxf,"front");
          // fl_importDxf(dxf,"shield");
        }
  }

  module do_cutout()
    fl_cutoutLoop(cut_dirs, fl_preferredCutouts($this))
      if ($co_preferred)
        fl_new_cutout($this_bbox,$co_current,
          drift         = cut_drift,
          $fl_tolerance = fl_tolerance($co_current)
        ) do_footprint($FL_ADD=$FL_CUTOUT);

  module do_add() {
    translate(-Z(zoff)) {
      fl_color(fl_grey(30)) {
        fl_linear_extrude(direction=[X,90],length=FL_ETHER_FRAME_T)
          fl_importDxf(dxf,"front");
        translate(-X(plug_l))
          fl_linear_extrude(direction=[X,90],length=plug_l)
            difference() {
              fl_importDxf(dxf,"body");
              fl_importDxf(dxf,"plug");
            }
        translate(-X(plug_l)+Z($this_size.z-0.6))
          fl_cube(size=[$this_size.x-plug_l-FL_ETHER_FRAME_T, $this_size.y-2*(1.5+0.6),$this_size.z-0.6-zoff]
            ,octant=-X-Z
          );
        }
      fl_color("silver")
        translate(-X(plug_l))
          fl_linear_extrude(direction=[X,90],length=plug_l)
            fl_importDxf(dxf,"shield");
      }
  }

  fl_vmanage(verbs, type, octant=octant, direction=direction)
    if ($this_verb==FL_ADD)
      if (engine==str(FL_ETHER_NS,"/NopSCADlib"))
        rj45();
      else
        do_add();

    else if ($this_verb==FL_BBOX)
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

    else if ($this_verb==FL_CUTOUT)
      do_cutout();

    else if ($this_verb==FL_FOOTPRINT)
      do_footprint($FL_ADD=$FL_FOOTPRINT);
}
