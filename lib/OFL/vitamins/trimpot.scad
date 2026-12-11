/*!
 * trimpot engine file
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../../ext/NopSCADlib/lib.scad>

include <../foundation/unsafe_defs.scad>

use <../foundation/3d-engine.scad>
use <../foundation/bbox-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>
use <../foundation/util.scad>

// namespace
FL_TRIM_NS    = "trim";

FL_TRIM_POT10  = let(
  sz    = [9.5,10+1.5,4.8],
  bbox  = [[-sz.x/2,-sz.y/2-1.5/2,0],[sz.x/2,sz.y/2-1.5/2,sz.z]]
) fl_Object(bbox,
    name            = "ten turn trimpot",
    engine          = FL_TRIM_NS,
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT],
    others          = [fl_preferredCutouts(value=[-Y]),]
);

FL_TRIM_INV  = fl_Inventory([
  FL_TRIM_POT10,
]);

/*!
 * Trimmer potentiometer engine.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                    |
 * | ------------- | --------- | ---------------------------------------------- |
 * | $fl_thickness | Parameter | FL_CUTOUT thickness (see fl_canonicalThickness())  |
 * | $fl_tolerance | Parameter | FL_CUTOUT tolerance (see fl_canonicalTolerance())  |
 */
module fl_trimpot(
  //! supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT (see fl_supportedVerbs())
  verbs       = FL_ADD,
  type,
  //! translation applied to cutout (default 0)
  cut_drift=0,
  //! FL_CUTOUT direction list. Defaults to 'preferred' cutout direction
  cut_dirs,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
) {
  cut_dirs  = fl_cut_dirs(cut_dirs,type);

  // unsupported verbs are rejected by fl_vmanage{} (see fl_supportedVerbs())
  fl_vmanage(verbs,type,octant,direction) {
    if ($this_verb==FL_ADD)
      trimpot10();

    else if ($this_verb==FL_BBOX)
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

    else if ($this_verb==FL_CUTOUT)
      fl_cutoutLoop(cut_dirs,fl_preferredCutouts(type))
        if ($co_preferred)
          fl_new_cutout($this_bbox,$co_current,drift=cut_drift,trim=[0,5.1,0])
            trimpot10();
  }
}
