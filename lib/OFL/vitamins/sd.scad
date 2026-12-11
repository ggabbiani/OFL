/*!
 * Secure Digital flash memory card for OpenSCAD Foundation Library.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
include <../../ext/NopSCADlib/vitamins/pcb.scad>

use <../foundation/bbox-engine.scad>
use <../foundation/3d-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>
use <../foundation/util.scad>

//! sd namespace
FL_SD_NS  = "sd";

FL_SD_MOLEX_uSD_SOCKET = let(
  // size  = [12, 11.5, 1.28]
  size  = [13, 11.5, 1.28]
) fl_Object(
  [[-size.x/2,-size.y/2,0],[+size.x/2,+size.y/2,+size.z]],
  name            = "FL_SD_MOLEX_uSD_SOCKET",
  supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT],
  others          = [
    // fl_director(value=-Y),fl_rotor(value=+X),
    fl_preferredCutouts(value=[-FL_Y]),
  ]
);

//! sd inventory
FL_SD_INV = fl_Inventory([
  FL_SD_MOLEX_uSD_SOCKET
]);

/*!
 * micro SD socket
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                    |
 * | ------------- | --------- | ---------------------------------------------- |
 * | $fl_thickness | Parameter | FL_CUTOUT thickness (see fl_canonicalThickness())  |
 * | $fl_tolerance | Parameter | FL_CUTOUT tolerance (see fl_canonicalTolerance())  |
 */
module fl_sd_usocket(
  //! supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT (see fl_supportedVerbs())
  verbs       = FL_ADD,
  //! Secure Digital flash memory card socket type
  type,
  //! translation applied to cutout
  cut_drift=0,
  //! FL_CUTOUT direction list. Defaults to 'preferred' cutout direction
  cut_dirs,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
) {
  assert(is_list(verbs)||is_string(verbs),verbs);
  cut_dirs  = fl_cut_dirs(cut_dirs,type);

  module do_print()
    rotate(-90,Z)
      uSD($this_size);

  fl_vmanage(verbs,type,octant=octant,direction=direction) {
    if ($this_verb==FL_ADD)
      do_print();

    else if ($this_verb==FL_BBOX)
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

    else if ($this_verb==FL_CUTOUT)
      fl_cutoutLoop(cut_dirs,fl_preferredCutouts(type))
        if ($co_preferred)
          fl_new_cutout($this_bbox,$co_current,drift=cut_drift)
            do_print();
  }
}
