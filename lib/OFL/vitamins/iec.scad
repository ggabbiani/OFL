/*!
 * NopSCADlib IEC wrapper library. This library wraps NopSCADlib IEC instances
 * into the OFL APIs.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../../ext/NopSCADlib/core.scad>
include <../../ext/NopSCADlib/vitamins/iecs.scad>

include <../foundation/unsafe_defs.scad>
include <screw.scad>

use <../foundation/type-engine.scad>

FL_IEC_NS="iec";

/*!
 * IEC fused inlet JR-101-1F.
 *
 * ![FL_IEC_FUSED_INLET](256x256/fig_FL_IEC_FUSED_INLET.png)
 */
FL_IEC_FUSED_INLET                  = fl_IEC(IEC_fused_inlet,name="FL_IEC_FUSED_INLET");
/*!
 * IEC fused inlet old.
 *
 * ![FL_IEC_FUSED_INLET](256x256/fig_FL_IEC_FUSED_INLET2.png)
 */
FL_IEC_FUSED_INLET2                 = fl_IEC(IEC_fused_inlet2,name="FL_IEC_FUSED_INLET2");
/*!
 * IEC320 C14 switched fused inlet module.
 *
 * ![FL_IEC_320_C14_SWITCHED_FUSED_INLET](256x256/fig_FL_IEC_320_C14_SWITCHED_FUSED_INLET.png)
 */
FL_IEC_320_C14_SWITCHED_FUSED_INLET = fl_IEC(IEC_320_C14_switched_fused_inlet,name="FL_IEC_320_C14_SWITCHED_FUSED_INLET");
/*!
 * IEC inlet.
 *
 * ![FL_IEC_INLET](256x256/fig_FL_IEC_INLET.png)
 */
FL_IEC_INLET                        = fl_IEC(IEC_inlet,name="FL_IEC_INLET");
/*!
 * IEC inlet for ATX.
 *
 * ![FL_IEC_INLET_ATX](256x256/fig_FL_IEC_INLET_ATX.png)
 */
FL_IEC_INLET_ATX                    = fl_IEC(IEC_inlet_atx,name="FL_IEC_INLET_ATX");
/*!
 * IEC die cast inlet for ATX.
 *
 * ![FL_IEC_INLET_ATX2](256x256/fig_FL_IEC_INLET_ATX2.png)
 */
FL_IEC_INLET_ATX2                   = fl_IEC(IEC_inlet_atx2,name="FL_IEC_INLET_ATX2");
/*!
 * IEC inlet filtered.
 *
 * ![FL_IEC_YUNPEN](256x256/fig_FL_IEC_YUNPEN.png)
 */
FL_IEC_YUNPEN                       = fl_IEC(IEC_yunpen,name="FL_IEC_YUNPEN");
/*!
 * IEC outlet RS 811-7193.
 *
 * ![FL_IEC_OUTLET](256x256/fig_FL_IEC_OUTLET.png)
 */
FL_IEC_OUTLET                       = fl_IEC(IEC_outlet,name="FL_IEC_OUTLET");

FL_IEC_INV = fl_Inventory([
  FL_IEC_FUSED_INLET,
  FL_IEC_FUSED_INLET2,
  FL_IEC_320_C14_SWITCHED_FUSED_INLET,
  FL_IEC_INLET,
  FL_IEC_INLET_ATX,
  FL_IEC_INLET_ATX2,
  FL_IEC_YUNPEN,
  FL_IEC_OUTLET,
]);

/*!
 * IEC mains inlets and outlet constructor. It wraps the corresponding
 * NopSCADlib object.
 */
function fl_IEC(nop,name,description) = let(
  w           = iec_width(nop),
  h           = iec_flange_h(nop),
  spades      = iec_spades(nop),
  description = description ? description : nop[1]
) fl_Object(
  [[-w/2,-h/2,-iec_depth(nop)-spades[0][1]],[+w/2,+h/2,+iec_flange_t(nop)+iec_bezel_t(nop)]],
  name            = name,
  description     = description,
  engine          = FL_IEC_NS,
  // FL_DRILL and FL_LAYOUT need screw holes (lugless models have none)
  supported_verbs = concat([FL_ADD,FL_BBOX,FL_CUTOUT,FL_MOUNT],iec_pitch(nop) ? [FL_DRILL,FL_LAYOUT] : []),
  others          = [
    fl_nopSCADlib(value=nop),
    fl_screw(value=iec_screw(nop)), // FIXME: shouldn't be an fl_screw_specs() instead?
  ]
);

/*!
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                              |
 * | ------------- | --------- | -------------------------------------------------------- |
 * | $fl_thickness | Parameter | used in FL_CUTOUT, FL_DRILL and FL_MOUNT (+Z value only)  |
 * | $fl_tolerance | Parameter | used during FL_CUTOUT. See also fl_canonicalTolerance()      |
 * | $FL_BBOX      | Root      | FL_BBOX attribute                                        |
 * | $FL_CUTOUT    | Root      | FL_CUTOUT attribute                                      |
 * | $fl_thickness | Children  | FL_LAYOUT scalar thickness along +Z                      |
 * | $iec_screw    | Children  | FL_LAYOUT native OFL screw used by the IEC               |
 * |               | Children  | see fl_vmanage{} Children context                        |
 */
module fl_iec(
  //! supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT, FL_MOUNT, plus FL_DRILL and FL_LAYOUT for models with screw holes (see fl_supportedVerbs())
  verbs       = FL_ADD,
  this,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
) {

  module engine() let(
    // thickness only along +Z, passed also to sub-components and children
    thick         = fl_thickness(+Z),
    $fl_thickness = thick,
    tolerance     = fl_tolerance(),
    nop           = fl_nopSCADlib($this),
    specs         = iec_screw(nop),
    screw         = fl_Screw(specs,longer_than=thick) // true OFL screw
  ) if ($this_verb==FL_ADD)
      iec(nop);

    else if ($this_verb==FL_BBOX)
      fl_bb_add(corners=$this_bbox, $FL_ADD=$FL_BBOX);

    else if ($this_verb==FL_CUTOUT) assert(thick>=0) assert(tolerance>=0)
      // exceeds by $FL_EPSILON the entry face
      translate(+Z($FL_EPSILON))
        fl_linear_extrude(direction=[-Z,0], length=iec_depth(nop)+thick+2*$FL_EPSILON)
          fl_square(size=[iec_body_w(nop)+2*tolerance,iec_body_h(nop)+2*tolerance], corners=iec_body_r(nop)+tolerance, $FL_ADD=$FL_CUTOUT);

    else if ($this_verb==FL_DRILL) {
      if (thick)
        iec_screw_positions(nop)
          fl_screw(FL_DRILL,screw);

    } else if ($this_verb==FL_LAYOUT) {
      translate(+Z(iec_flange_t(nop)))
        iec_screw_positions(nop) let(
          $iec_screw = screw
        ) children();

    } else if ($this_verb==FL_MOUNT) assert(thick>=0)
      iec_assembly(nop, thick);

  fl_vmanage(verbs,this,octant=octant,direction=direction)
    engine()
      children();
}
