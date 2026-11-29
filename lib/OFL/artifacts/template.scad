/*!
 * Artifact template for OpenSCAD Foundation Library.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../foundation/unsafe_defs.scad>

use <../foundation/3d-engine.scad>
use <../foundation/type-engine.scad>

//! prefix used for namespacing
__FL_TMP_NS  = "tmp";

//! package inventory as a list of pre-defined and ready-to-use 'objects'
__FL_TMP_INV = fl_Inventory([
]);

/*!
 * Constructor of a new object (see fl_Object()).
 *
 * The verbs supported by the object are declared as data (see
 * fl_supportedVerbs()): fl_vmanage{} rejects any other verb (FL_AXES is always
 * accepted). When they depend on the object data, build the list with one
 * «if» per verb (ex. `if (holes) FL_DRILL`).
 */
function __fl_Template(
  //! object name
  name,
  //! optional description
  description
)  = let(
  // constructor specific variables
  bbox  = [[0,0,0],[1,1,1]]
  // ...
) fl_Object(
  bbox,
  name            = name,
  description     = description,
  engine          = __FL_TMP_NS,
  supported_verbs = [
    FL_ADD,
    FL_BBOX,
    FL_CUTOUT,
    FL_DRILL,
    FL_LAYOUT,
    FL_MOUNT,
  ],
  others = [
    // object specific properties
  ]
);

/*!
 * Engine template: copy, rename and fill.
 *
 * Every module and function documents its runtime contexts as in the
 * following table (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name     | Context  | Description                                 |
 * | -------- | -------- | ------------------------------------------- |
 * | $FL_BBOX | Root     | rendering attribute of the bounding box     |
 * |          | Children | see fl_vmanage{} Children context           |
 */
module __fl_template(
  //! supported verbs: see fl_supportedVerbs(), plus FL_AXES
  verbs       = FL_ADD,
  this,
  // ==========================================================================
  // module specific parameters
  parameter,
  // ...
  // ==========================================================================
  //! when undef native positioning is used
  octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction
) {
  // run with an execution context set by fl_vmanage{}
  module engine() let(
    // start of engine specific internal variables
    dummy_var = "whatever you need"
  ) if ($this_verb==FL_ADD) {
      // your code ...

    } else if ($this_verb==FL_BBOX)
      // ... this should be enough
      fl_bb_add(corners=$this_bbox,$FL_ADD=$FL_BBOX);

    else if ($this_verb==FL_CUTOUT) {
      // your code ...

    } else if ($this_verb==FL_DRILL) {
      // your code ...

    } else if ($this_verb==FL_LAYOUT) {
      // your code ...

    } else if ($this_verb==FL_MOUNT) {
      // your code ...
    }
    // no final else: unsupported verbs are rejected by fl_vmanage{}

  // fl_vmanage() manages standard parameters and prepares the execution
  // context for the engine.
  fl_vmanage(verbs,this,octant=octant,direction=direction)
    engine()
      children();
}
