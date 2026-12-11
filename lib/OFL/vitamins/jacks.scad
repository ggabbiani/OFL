/*!
 * NopSCADlib Jack definitions wrapper.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../foundation/3d-engine.scad>
include <../foundation/connect.scad>
include <../foundation/label.scad>

use <../foundation/3d-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/util.scad>

FL_JACK_NS = "jack";

/*!
 * 'Barrel' jack plug.
 *
 * The supported cutout direction on +X is circular allowing the carving for
 * jack plug insertion:
 *
 * ![preferred cutouts on +x](256x256/fig_jack_barrel_supported_cutouts.png)
 *
 */
FL_JACK_BARREL = let(
  // following data definitions taken from NopSCADlib jack() module
  l = 12,
  w = 7,
  h = 6,
  ch = 2.5,
  // calculated bounding box corners
  bbox      = [[-l/2,-w/2,0],[+l/2+ch,+w/2,h]]
) fl_Object(bbox, name="FL_JACK_BARREL", engine=str(FL_JACK_NS,"/barrel"),
  supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT],
  others=[fl_preferredCutouts(value=[+X])]
);

/*!
 * Edge mount jack PCB connector.
 *
 * The supported cutout direction on -Y is circular allowing the carving for
 * jack plug insertion:
 *
 * ![preferred cutouts on -y](256x256/fig_jack_edge_supported_cutouts.png)
 *
 */
FL_JACK_MCXJPHSTEM1 = let(
  name  = "50Ω MCX EDGE MOUNT JACK PCB CONNECTOR",
  w     = 6.7,
  l     = 9.3,
  h     = 5,
  sz    = [w,l,h],
  axis  = [0,0,0.4],
  bbox  = [[-w/2,0,-h/2+axis.z],[+w/2,l,+h/2+axis.z]],
  d_ext = 6.7,
  head  = 6.25,
  tail  = sz.y - head,
  jack  = sz.y-2
) fl_Object(bbox, name=name, engine=str(FL_JACK_NS,"/mcx edge mount"),
  supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
  others=[
  fl_preferredCutouts(value=[-Y]),
  fl_connectors(value=[
    conn_Socket("antenna",+FL_X,-FL_Z,[0,0,axis.z],size=3.45,octant=-FL_X-FL_Y,direction=[-FL_Z,180])
  ]),
  ["axis of symmetry",  axis],
  ["external diameter", d_ext],
  ["head",              head],
  ["tail",              tail],
  ["jack length",       jack]
]);

FL_JACK_INV = fl_Inventory([
  FL_JACK_BARREL,
  FL_JACK_MCXJPHSTEM1,
]);

/*!
 * Common jack engine adapter.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name             | Context   | Description                                           |
 * | ---------------- | --------- | ----------------------------------------------------- |
 * | $fl_thickness    | Parameter | Used during FL_CUTOUT (see also fl_canonicalThickness())  |
 * | $fl_tolerance    | Parameter | Used during FL_CUTOUT (see fl_canonicalTolerance())       |
 *
 */
module fl_jack(
  //! supported verbs: depending on the jack type (see fl_supportedVerbs()), FL_AXES always included
  verbs     = FL_ADD,
  type,
  //! translation applied to cutout
  cut_drift = 0,
  //! FL_CUTOUT direction list. Defaults to 'supported' cutout direction
  cut_dirs,
  //! when undef native positioning is used
  octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction
) {
  assert(type);

  engine    = fl_engine(type);
  cut_dirs  = fl_cut_dirs(cut_dirs,type);

  if (engine==str(FL_JACK_NS,"/barrel"))
    fl_jack_barrelEngine(verbs,type,cut_drift,cut_dirs,octant,direction);
  else if (engine==str(FL_JACK_NS,"/mcx edge mount"))
    fl_jack_mcxjphstem1Engine(verbs,type,cut_drift,cut_dirs,octant,direction);
  else
    assert(false,str("Engine '",engine,"' unknown."));
}

/*!
 * Barrel jack engine.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name             | Context   | Description                                           |
 * | ---------------- | --------- | ----------------------------------------------------- |
 * | $fl_thickness    | Parameter | Used during FL_CUTOUT (see also fl_canonicalThickness())  |
 * | $fl_tolerance    | Parameter | Used during FL_CUTOUT (see fl_canonicalTolerance())       |
 */
module fl_jack_barrelEngine(
  //! supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT (see fl_supportedVerbs())
  verbs       = FL_ADD,
  type,
  //! translation applied to cutout
  cut_drift=0,
  //! See fl_jack{}.
  co_dirs,
  //! when undef native positioning is used
  octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction
) fl_vmanage(verbs,type,octant,direction) let(
  ) if ($this_verb==FL_ADD)
      jack();
    else if ($this_verb==FL_BBOX)
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);
    else if ($this_verb==FL_CUTOUT)
      fl_cutoutLoop(co_dirs, fl_preferredCutouts(type))
        if ($co_preferred)
          fl_new_cutout($this_bbox,$co_current,
            drift         = function() cut_drift+($co_preferred ? -2.5 : 0),
            trim          = function() $co_preferred ? X(-$this_size.x/2) : undef,
            $fl_tolerance = fl_tolerance($co_current)
          ) jack();

// FIXME: issue when directing, likely to be related to the 'D' matrix when director is not +Z
/*!
 * Engine for RF MCX edge mount jack pcb connector
 * specs taken from https://www.rfconnector.com/mcx/edge-mount-jack-pcb-connector
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name             | Context   | Description                                           |
 * | ---------------- | --------- | ----------------------------------------------------- |
 * | $fl_thickness    | Parameter | Used during FL_CUTOUT (see also fl_canonicalThickness())  |
 * | $fl_tolerance    | Parameter | Used during FL_CUTOUT (see fl_canonicalTolerance())       |
 */
module fl_jack_mcxjphstem1Engine(
  //! supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT, FL_FOOTPRINT (see fl_supportedVerbs())
  verbs       = FL_ADD,
  type,
  //! translation applied to cutout
  cut_drift=0,
  //! See fl_jack{}.
  co_dirs,
  //! when undef native positioning is used
  octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction
) {
  assert(is_list(verbs)||is_string(verbs),verbs);

  bbox    = fl_bb_corners(type);
  size    = fl_bb_size(type);
  d_ext   = fl_get(type,"external diameter");
  axis    = fl_get(type, "axis of symmetry");
  head    = fl_get(type,"head");
  tail    = fl_get(type,"tail");
  jack    = fl_get(type,"jack length");
  Mshape  = T(+fl_Y(size.y)) * Rx(90);
  conns   = fl_connectors(type);

  module do_add() {
    multmatrix(Mshape) {
      fl_color("gold") {
        difference() {
          fprint();
          // pass-through
          translate([0,axis.z,-$FL_EPSILON])
            fl_cylinder(d=3.45,h=size.y+2*$FL_EPSILON);
          // blind cuts: exceeding only the entry face
          translate([0,0,-$FL_EPSILON])
            fl_cube(size=[size.x,size.z,size.y-head+$FL_EPSILON],octant=-FL_Y+FL_Z);
          translate([0,axis.z,-$FL_EPSILON])
            fl_cube(size=[size.x,size.z,size.y-head+$FL_EPSILON],octant=+FL_Y+FL_Z);
        }
        // the tubes compenetrate by $FL_EPSILON the wall they are inserted in
        // female jack
        let(l=jack)
        translate([0,axis.z,0])
          fl_tube(d=0.95+2*$FL_EPSILON,thick=0.1+$FL_EPSILON,h=l);
        // closing bottom
        translate([0,axis.z,size.y-head])
          fl_tube(d=3.45+2*$FL_EPSILON,thick=(3.45-1.88)/2+$FL_EPSILON,h=1);
      }
      fl_color("white") translate([0,axis.z,size.y-head])
        fl_tube(d=1.88+2*$FL_EPSILON,thick=(1.88-0.95)/2+$FL_EPSILON,h=1);
    }
  }

  module do_cutout() {
    fl_cutoutLoop(co_dirs, fl_preferredCutouts(type))
      fl_new_cutout(bbox,$co_current,drift=cut_drift, $fl_tolerance=fl_tolerance($co_current))
        if ($co_preferred)
          multmatrix(Mshape)
            translate([0,axis.z,size.y])
              fl_cylinder(d=3.45+fl_tolerance($co_current)*2,h=fl_thickness($co_current));
  }

  module fprint() {
    difference() {
      translate(+fl_Y(axis.z))
        fl_cylinder(d=d_ext,h=size.y);
      // cuts exceeding both ends by $FL_EPSILON
      // lower cut
      translate(-Z($FL_EPSILON))
        fl_cube(size=[size.x,size.z,size.y+2*$FL_EPSILON],octant=-FL_Y+FL_Z);
      // upper cut
      translate([0,size.z/2+axis.z,-$FL_EPSILON])
        fl_cube(size=[size.x,size.z,size.y+2*$FL_EPSILON],octant=+FL_Y+FL_Z);
    }
    fl_cube(size=[4.8,size.z/2-axis.z,size.y],octant=-FL_Y+FL_Z);
  }

  module do_footprint() {
    multmatrix(Mshape)
      fprint();
  }

  fl_vmanage(verbs,type,octant,direction) {
    if ($this_verb==FL_ADD) {
      do_add();

    } else if ($this_verb==FL_BBOX) {
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

    } else if ($this_verb==FL_CUTOUT) {
      do_cutout();

    } else if ($this_verb==FL_FOOTPRINT) {
      do_footprint();
    }
  }
}
