/*!
 * Generic caddy artifact.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../foundation/core.scad>

use <../foundation/bbox-engine.scad>
use <../foundation/fillet.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>

//! Caddy's namespace
FL_NS_CAD = "cad";
//! scalar added to each internal payload dimension when $fl_clearance is undef
FL_CAD_CLEARANCE = fl_JNgauge;

//! walls thickness in the fixed form [[-x,+x],[-y,+y],[-z,+z]]
function fl_cad_thick(type,value)     = fl_property(type,"cad/walls thickness",value);
//! faces defined by their orthonormal axis in floating semi-axis list format
function fl_cad_faces(type,value)     = fl_property(type,"cad/faces",value);
//! fillet radius, 0 when no fillet is inserted
function fl_cad_fillet(type,value)    = fl_property(type,"cad/fillet radius",value);

/*!
 * Caddy constructor: builds a caddy object around the passed «medium».
 *
 * The caddy bounding box is the medium one enlarged by clearance, fillet and
 * walls thickness along the passed «faces», while its payload is the medium
 * bounding box plus clearance and fillet.
 *
 * The clearance (scalar added to each internal payload dimension) is not a
 * property: it is read from the $fl_clearance parameter context by
 * fl_caddy{}. Since it affects both the bounding box and the payload, they
 * are function literals evaluated when retrieved (see fl_bb_corners() and
 * fl_payload()): they must be read with the same $fl_clearance passed to
 * fl_caddy{}.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name           | Context   | Description                                                                  |
 * | -------------- | --------- | ---------------------------------------------------------------------------- |
 * | $fl_clearance  | Parameter | read when bounding box and payload are retrieved, not at construction time  |
 */
function fl_Caddy(
  //! the carried object
  medium,
  /*!
   * walls thickness in the fixed form: `[[-x,+x],[-y,+y],[-z+z]]`
   *
   * Passed as scalar means same thickness for all the six walls:
   * `[[«thick»,«thick»],[«thick»,«thick»],[«thick»«thick»]]`.
   *
   * examples:
   *
   * ```
   * thick=[[0,2.5],[0,0],[5,0]]
   * thick=2.5
   * ```
   */
  thick,
  //! faces defined by their orthonormal axis in floating semi-axis list format
  faces,
  //! fillet radius, when > 0 a fillet is inserted where needed
  fillet    = 0
) = assert(medium) assert(!is_undef(thick)) assert(faces) let(
  thick = is_num(thick) ? [[thick,thick],[thick,thick],[thick,thick]] : thick,
  // payload with clearance and fillet, from the current $fl_clearance
  pload = function() let(
    clearance = fl_clearance(default=FL_CAD_CLEARANCE),
    d         = clearance+fillet,
    pload     = fl_bb_corners(medium),
    delta     = [
      [fl_isSet(-X,faces)?d:0, fl_isSet(-Y,faces)?d:0, fl_isSet(-Z,faces)?clearance:0],
      [fl_isSet(+X,faces)?d:0, fl_isSet(+Y,faces)?d:0, fl_isSet(+Z,faces)?clearance:0]
    ]) [pload[0]-delta[0],pload[1]+delta[1]],
  // walls thickness along the enabled faces
  walls = [
    [fl_isSet(-X,faces)?thick.x[0]:0, fl_isSet(-Y,faces)?thick.y[0]:0, fl_isSet(-Z,faces)?thick.z[0]:0],
    [fl_isSet(+X,faces)?thick.x[1]:0, fl_isSet(+Y,faces)?thick.y[1]:0, fl_isSet(+Z,faces)?thick.z[1]:0]
  ]
) fl_Object(
  // bounding box = payload + walls thickness
  bbox            = function(type,key,value) let(p=pload()) [p[0]-walls[0],p[1]+walls[1]],
  pload           = function(type,key,value) pload(),
  name            = let(name=fl_optional(medium,"name")) name ? str("caddy for ",name) : undef,
  engine          = FL_NS_CAD,
  // FL_ADD, FL_BBOX, FL_FOOTPRINT and FL_PAYLOAD are implemented by the caddy
  // itself, FL_ASSEMBLY draws the medium while the remaining ones are just
  // propagated to the medium: they are supported only when the medium does
  supported_verbs = let(
    m = fl_supportedVerbs(medium)
  ) assert(m,"medium without supported verbs: declare them in its constructor") [
    FL_ADD, FL_ASSEMBLY, FL_BBOX,
    if (fl_isSet(FL_CUTOUT,m)) FL_CUTOUT,
    if (fl_isSet(FL_DRILL,m))  FL_DRILL,
    FL_FOOTPRINT,
    if (fl_isSet(FL_LAYOUT,m)) FL_LAYOUT,
    if (fl_isSet(FL_MOUNT,m))  FL_MOUNT,
    FL_PAYLOAD
  ],
  others          = [
    fl_cad_thick(value=thick),
    fl_cad_faces(value=faces),
    fl_cad_fillet(value=fillet),
  ]
);

/*!
 * Caddy engine.
 *
 * Even if not mandatory - when passed - children will be used during
 * FL_ADD (for drilling), FL_ASSEMBLY (for rendering) and FL_LAYOUT.
 *
 * Children must implement the following verbs:
 *
 * - FL_DRILL,FL_CUTOUT (used during FL_ADD, unsupported verbs are ignored:
 *   see fl_ignoreUnsupportedVerbs())
 * - FL_ADD,FL_ASSEMBLY (used during FL_ASSEMBLY, unsupported verbs are ignored)
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name           | Context   | Description                                                                |
 * | -------------- | --------- | -------------------------------------------------------------------------- |
 * | $FL_ASSEMBLY   | Root      | FL_ASSEMBLY attribute                                                      |
 * | $FL_BBOX       | Root      | FL_BBOX attribute                                                          |
 * | $FL_FOOTPRINT  | Root      | FL_FOOTPRINT attribute                                                     |
 * | $FL_PAYLOAD    | Root      | FL_PAYLOAD attribute                                                       |
 * | $fl_clearance  | Parameter | scalar added to each internal payload dimension (default FL_CAD_CLEARANCE) |
 * | $cad_verbs     | Children  | list of verbs to be executed by children()                                 |
 * | $fl_thickness  | Children  | walls thickness plus clearance and fillet, for children                    |
 * |                | Children  | see fl_vmanage{} Children context                                          |
 */
module fl_caddy(
  //! supported verbs: see fl_supportedVerbs(), plus FL_AXES
  verbs       = FL_ADD,
  //! caddy object built by fl_Caddy()
  this,
  //! defines the value of $cad_verbs passed to children
  lay_verbs   =[],
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
) {
  assert(is_list(verbs)||is_string(verbs),verbs);
  assert(fl_engine(this)==FL_NS_CAD,"«this» must be a caddy built by fl_Caddy()");

  thick     = fl_cad_thick(this);
  faces     = fl_cad_faces(this);
  clearance = fl_clearance(default=FL_CAD_CLEARANCE);
  fillet    = fl_cad_fillet(this);
  bbox      = fl_bb_corners(this);
  pload     = fl_payload(this);
  size      = bbox[1]-bbox[0];
  // delta to add to children thicknesses
  t_deltas  = let(d=(clearance+fillet)) [
    [fl_isSet(-X,faces)?d:0,        fl_isSet(+X,faces)?d:0],
    [fl_isSet(-Y,faces)?d:0,        fl_isSet(+Y,faces)?d:0],
    [fl_isSet(-Z,faces)?clearance:0,fl_isSet(+Z,faces)?clearance:0]
  ];

  module context(verbs=[]) let(
    $cad_verbs      = verbs,
    $fl_thickness   = thick+t_deltas
  ) children();

  module do_add() {
    difference() {
      translate(bbox[0]) {
        for(f=faces)
          if (f==+FL_X) {
            translate(+fl_X(size.x)) fl_cube(size=[thick.x[1],size.y,size.z],octant=-FL_X+FL_Y+FL_Z);
          } else if (f==-FL_X) {
            fl_cube(size=[thick.x[0],size.y,size.z],octant=+FL_X+FL_Y+FL_Z);
          } else if (f==+FL_Y) {
            translate(+fl_Y(size.y)) fl_cube(size=[size.x,thick.y[1],size.z],octant=+FL_X-FL_Y+FL_Z);
          } else if (f==-FL_Y) {
            fl_cube(size=[size.x,thick.y[0],size.z],octant=+FL_X+FL_Y+FL_Z);
          } else if (f==+FL_Z) {
            translate(+fl_Z(size.z)) fl_cube(size=[size.x,size.y,thick.z[1]],octant=+FL_X+FL_Y-FL_Z);
          } else if (f==-FL_Z) {
            fl_cube(size=[size.x,size.y,thick.z[0]],octant=+FL_X+FL_Y+FL_Z);
          }
        if (fillet) {
          if (fl_isSet(+FL_X,faces) && fl_isSet(-FL_Z,faces))
            translate([size.x-thick.x[1],0,thick.z[0]]) fl_fillet([FL_ADD],r=fillet,h=size.y,direction=[+FL_Y,180]);
          if (fl_isSet(+FL_X,faces) && fl_isSet(+FL_Z,faces))
            translate([size.x-thick.x[1],0,size.z-thick.z[1]]) fl_fillet([FL_ADD],r=fillet,h=size.y,direction=[+FL_Y,90]);
          if (fl_isSet(+FL_Z,faces) && fl_isSet(-FL_X,faces))
            translate([thick.x[0],0,size.z-thick.z[1]]) fl_fillet([FL_ADD],r=fillet,h=size.y,direction=[+FL_Y,0]);
          if (fl_isSet(-FL_X,faces) && fl_isSet(-FL_Z,faces))
            translate([thick.x[0],0,thick.z[0]]) fl_fillet([FL_ADD],r=fillet,h=size.y,direction=[+FL_Y,-90]);
          if (fl_isSet(-FL_Y,faces) && fl_isSet(-FL_Z,faces))
            translate([0,thick.y[0],thick.z[0]]) fl_fillet([FL_ADD],r=fillet,h=size.x,direction=[+FL_X,+90]);
          if (fl_isSet(+FL_Z,faces) && fl_isSet(-FL_Y,faces))
            translate([0,thick.y[0],size.z-thick.z[1]]) fl_fillet([FL_ADD],r=fillet,h=size.x,direction=[+FL_X,0]);
          if (fl_isSet(+FL_Z,faces) && fl_isSet(+FL_Y,faces))
            translate([0,size.y-thick.y[1],size.z-thick.z[1]]) fl_fillet([FL_ADD],r=fillet,h=size.x,direction=[+FL_X,-90]);
          if (fl_isSet(-FL_Z,faces) && fl_isSet(+FL_Y,faces))
            translate([0,size.y-thick.y[1],thick.z[0]]) fl_fillet([FL_ADD],r=fillet,h=size.x,direction=[+FL_X,+180]);
        }
      }
      // the medium could not support FL_CUTOUT
      context([FL_DRILL,FL_CUTOUT],$FL_DRILL="ON",$FL_CUTOUT="ON",$fl_ignore_unsupported_verbs=true)
        children();
    }
  }

  module engine()
    if ($this_verb==FL_ADD)
      fl_color()
        do_add()
          children();
    else if ($this_verb==FL_ASSEMBLY)
      // FL_DRAW is propagated to the medium, that could not support FL_ASSEMBLY
      context(FL_DRAW) let($FL_ADD=$FL_ASSEMBLY,$fl_ignore_unsupported_verbs=true) children();
    else if ($this_verb==FL_BBOX)
      fl_bb_add(corners=bbox,$FL_ADD=$FL_BBOX);
    else if ($this_verb==FL_CUTOUT)
      // the medium could not support FL_CUTOUT
      context([FL_CUTOUT]) let($fl_ignore_unsupported_verbs=true) children();
    else if ($this_verb==FL_DRILL)
      context([FL_DRILL]) children();
    else if ($this_verb==FL_FOOTPRINT)
      context(lay_verbs) fl_bb_add(corners=bbox,$FL_ADD=$FL_FOOTPRINT);
    else if ($this_verb==FL_LAYOUT)
      context(lay_verbs) children();
    else if ($this_verb==FL_MOUNT)
      context([FL_MOUNT]) children();
    else if ($this_verb==FL_PAYLOAD)
      fl_bb_add(pload,$FL_ADD=$FL_PAYLOAD);

  fl_vmanage(verbs,this,octant=octant,direction=direction)
    engine()
      children();

}