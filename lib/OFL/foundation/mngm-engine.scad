/*!
 * Verb management for OpenSCAD Foundation Library.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <unsafe_defs.scad>

use <bbox-engine.scad>

/*!
 * This module is the generic (i.e. valid for both two-dimensional and
 * three-dimensional spaces) low-level API implementing the main verb-driven
 * loop of each OFL API.
 *
 * Formally this is divided in three steps:
 *
 * 1. verb looping
 * 2. quadrant/octant translation (matrix «M»)
 * 3. orientation along a given direction / angle (matrix «D»)
 *
 * **1. Verb looping:**
 *
 * Each verb passed in the verb list parameter triggers the children modules
 * with an execution context describing:
 *
 * - the verb actually triggered (so the primitive to be implemented by children
 *   modules)
 * - the OpenSCAD character modifier (see [OpenSCAD User Manual/Modifier
 *   Characters](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Modifier_Characters))
 *
 * Passing a verb list like `[FL_ADD, FL_DRILL]` will loop children modules two
 * times, once for the FL_ADD implementation and once for the FL_DRILL.
 *
 * The only exception to this is the FL_AXES verb, that needs to be executed
 * outside the children transformation pipeline (without applying matrix «M»).
 * FL_AXES implementation must be provided as child sub module with index equal
 * to 1.
 *
 * So a verb list like `[FL_ADD, FL_AXES, FL_DRILL]` will trigger the
 * 0-indexed child module twice: once for FL_ADD and once for FL_DRILL.
 *
 * FL_AXES will be executed separately by this API triggering the 1-indexed
 * child module if the following conditions are met:
 *
 * - FL_AXES is present in the verb list parameter
 * - the number of children sub module is >1.
 *
 * **2. Quadrant/octant translation**
 *
 * A coordinate system divides space in different zones,
 * four [quadrants](https://en.wikipedia.org/wiki/Quadrant_(plane_geometry)) for
 * two-dimensional spaces, eight
 * [octants](https://en.wikipedia.org/wiki/Octant_(solid_geometry)) for
 * three-dimensional ones.
 *
 * Using the bounding-box information provided by the «bbox» parameter, we can
 * place the shapes defined by children modules exactly in one of these zones
 * passing to this primitive the corresponding translation matrix «M».
 *
 * **3. Orientation**
 *
 * OFL can also orient shapes defined by child modules along any axis in space
 * and additionally rotate around it. This operation - available only for
 * three-dimensional spaces - is performed through the matrix «D».
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name           | Context   | Description                                       |
 * | -------------- | --------- | ------------------------------------------------- |
 * | $FL_<verb>     | Root      | verb attribute providing $this_modifier (see fl_verb2modifier()) |
 * | $dbg_Assert    | Parameter | parameter checks enabled (see fl_dbg_assert())    |
 * | $this_verb     | Children  | current parsed verb                               |
 * | $this_modifier | Children  | current verb modifier (one of "OFF", "ON", "DEBUG", "ONLY" or "TRANSPARENT") |
 */
module fl_generic_vloop(
  //! verb list
  verbs,
  //! mandatory bounding box
  bbox,
  //! translation matrix used for positioning
  M = I,
  //! transformation matrix used for orientation
  D = I
) {

  /*
   * Removes any FL_AXES verb from «verb_list», then triggers children.
   *
   * Context variables:
   *
   * | Name         | Context   | Description
   * | ---          | ---       | ---
   * | $_has_axes_  | Children  | true when FL_AXES was actually removed from «verb_list»
   * | $_verbs_     | Children  | «verb_list» without any FL_AXES occurrence
   */
  module filter(verb_list) {
    flat  = is_list(verb_list) ? verb_list : [verb_list];
    let(
      $_has_axes_ = fl_list_has(flat,FL_AXES),
      $_verbs_    = fl_list_filter(flat,function(item) item!=FL_AXES)
    ) children();
  }

  /*
   * Parse verbs and trigger children
   *
   * Context variables:
   *
   * | Name           | Context   | Description
   * | ---            | ---       | ---
   * | $this_verb     | Children  | current executing verb
   * | $this_modifier | Children  | current verb modifier (one of "OFF", "ON", "DEBUG", "ONLY" or "TRANSPARENT")
   */
  module parse(verbs) {
    for($this_verb=verbs) {
      tokens  = fl_split($this_verb);

      if (fl_isSet("**DEPRECATED**",tokens))
        fl_trace(str("***WARN*** ", tokens[0], " is marked as DEPRECATED and will be removed in future version!"),always=true);

      else if (fl_isSet("**OBSOLETE**",tokens))
        fl_error([tokens[0], "is marked as OBSOLETE!"]);

      let(
        $this_modifier = fl_verb2modifier($this_verb)
      ) children();
    }
  }

  if (fl_dbg_assert()) {
    assert(is_list(verbs)||is_string(verbs),verbs)
    assert(is_list(bbox),bbox)
    assert($children<=2,$children);
  }

  size  = bbox ? bbox[1]-bbox[0] : undef;

  multmatrix(D)
    filter(verbs) {
      multmatrix(M)
        union()
          parse($_verbs_)
            children(0);

      // FL_AXES WITHOUT octant transformations (i.e. matrix M)
      if ($_has_axes_ && $children>1 && size) {
        let(
          $this_verb     = FL_AXES,
          $this_modifier = fl_verb2modifier($this_verb)
        ) children(1);
      }
    }
}

/*!
 * Checks «verbs» against the verbs supported by «this» (see
 * fl_supportedVerbs()), returning «verbs» unchanged. FL_AXES is always
 * accepted, being implemented by the library itself. An object declaring no
 * supported verbs is an error.
 *
 * When the context variable $fl_ignore_unsupported_verbs is true, unsupported
 * verbs are silently filtered out instead of raising an error. This is meant
 * for parents propagating their verbs to components (ex. FL_ASSEMBLY passed
 * to a component not implementing it).
 *
 * «caller» is the name of the OFL module used in the error message.
 *
 * Runtime contexts:
 *
 * | Name                         | Context   | Description                       |
 * | ---------------------------- | --------- | --------------------------------- |
 * | $fl_ignore_unsupported_verbs | Parameter | see fl_ignoreUnsupportedVerbs()   |
 */
function fl_verbsCheck(verbs,this,caller) = let(
    supported   = fl_supportedVerbs(this),
    list        = is_list(verbs) ? verbs : [verbs],
    accepted    = function(v) v==FL_AXES || fl_isSet(v,supported),
    unsupported = [for(v=list) if (!accepted(v)) v],
    names       = function(l) [for(v=l) fl_split(v)[0]]
  ) assert(supported,str(
      caller,": object ",fl_optional(this,"name")," declares no supported verbs (see fl_supportedVerbs())"
    ))
    !unsupported ? verbs
  : fl_ignoreUnsupportedVerbs() ? [for(v=list) if (accepted(v)) v]
  : assert(false,str(
      caller,": unsupported verb(s) ",names(unsupported),
      ", supported ones are ",names(supported)," (plus FL_AXES)"
    )) verbs;

/*!
 * Returns the value of $fl_ignore_unsupported_verbs (false when undef).
 *
 * When true, the next fl_vmanage{}/fl_2d_vmanage{} invocation filters out the
 * verbs not supported by its object instead of raising an error. The variable
 * is reset to false in the children context of fl_vmanage{}/fl_2d_vmanage{},
 * so that it affects only the object directly invoked by the parent and not
 * its sub-components.
 *
 * Example: a parent propagating its verbs to a component during FL_ASSEMBLY
 *
 *     let($fl_ignore_unsupported_verbs=true)
 *       fl_hd([FL_ADD,FL_ASSEMBLY],FL_HD_EVO860); // FL_ASSEMBLY is ignored
 *
 * Runtime contexts:
 *
 * | Name                         | Context   | Description                       |
 * | ---------------------------- | --------- | --------------------------------- |
 * | $fl_ignore_unsupported_verbs | Parameter | (bool) unsupported verbs filtered out instead of rejected |
 */
function fl_ignoreUnsupportedVerbs() =
  is_undef($fl_ignore_unsupported_verbs) ? false : $fl_ignore_unsupported_verbs;

/*!
 * This module is a high-level generic (i.e. valid for both two-dimensional and
 * three-dimensional spaces) version of fl_generic_vloop{}, it does pretty much
 * the same things but with an improved interface and an enriched children
 * context.
 *
 * «this» must declare its supported verbs (see fl_supportedVerbs()): any
 * unsupported verb is rejected before generating geometry (or filtered out
 * when fl_ignoreUnsupportedVerbs() is true, see fl_verbsCheck()).
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name                         | Context   | Description                                         |
 * | ---------------------------- | --------- | --------------------------------------------------- |
 * | $fl_clearance                | Parameter | clearance normalized for children (fl_canonicalClearance()) |
 * | $fl_thickness                | Parameter | thickness normalized for children (fl_canonicalThickness()) |
 * | $fl_tolerance                | Parameter | tolerance normalized for children (fl_canonicalTolerance()) |
 * | $fl_ignore_unsupported_verbs | Parameter | see fl_ignoreUnsupportedVerbs()                     |
 * | $this                        | Children  | managed object                                      |
 * | $this_verb                   | Children  | currently processed verb                            |
 * | $this_size                   | Children  | object dimensions                                   |
 * | $this_bbox                   | Children  | bounding box corners in [low,high] format           |
 * | $this_direction              | Children  | orientation in [director,rotation] format           |
 * | $fl_clearance                | Children  | clearance value for $this_verb                      |
 * | $fl_thickness                | Children  | thickness for $this_verb, in [[-X,+X],[-Y,+Y],[-Z,+Z]] form |
 * | $fl_tolerance                | Children  | tolerance value for $this_verb                      |
 * | $fl_ignore_unsupported_verbs | Children  | reset to false: affects only «this», not its sub-components |
 * |                              | Children  | see fl_generic_vloop{}                              |
 */
module fl_generic_vmanage(
  verbs,
  this,
  //! when undef native positioning is used
  positioning,
  //! desired direction [director,rotation], native direction when undef
  direction,
  //! function literal providing the positioning matrix M
  m = function(positioning,type) I,
  //! function literal providing the orientation matrix D
  d = function(direction) I
) {

  module context(verb) let(
    $this_verb      = verb,
    $this           = this,
    $this_size      = size,
    $this_bbox      = bbox,
    $this_direction = direction,
    $fl_clearance   = fl_canonicalClearance(),
    $fl_tolerance   = fl_canonicalTolerance(),
    $fl_thickness   = fl_canonicalThickness(),
    // affects only this object, not its sub-components
    $fl_ignore_unsupported_verbs = false
  ) children();

  // parent_module(2) is the OFL module calling fl_vmanage{}/fl_2d_vmanage{},
  // when they are called directly from the top level the stack is shorter
  caller  = parent_module(min(2,$parent_modules-1));
  checked = fl_verbsCheck(verbs,this,caller);
  bbox    = fl_bb_corners(this);
  size    = bbox[1]-bbox[0];
  fl_generic_vloop(checked,bbox,m(positioning,this),d(direction)) {
    // children(0): executed once for every $this_verb in «verbs»
    fl_modifier($this_modifier)
      context($this_verb)
        children(0);
    // children(1): executed max once (if FL_AXES appears in «verbs»)
    fl_modifier($this_modifier)
      context($this_verb)
        children(1);
  }
}