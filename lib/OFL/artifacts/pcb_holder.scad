/*!
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */


include <spacer.scad>
include <../vitamins/pcbs.scad>

use <../foundation/bbox-engine.scad>
use <../foundation/mngm-engine.scad>

// TODO: shouldn't this be private?
function fl_pcbh_spacers(type,value) =  fl_property(type,"pcbh/list of spacers",value);

//**** Hole driven PCB holders ************************************************

/*!
 * Hole driven PCB holder constructor
 *
 * TODO: set PCB holder namespace as 'engine' property
 */
function fl_PCBHolder(
  //! PCB to be held
  pcb,
  /*!
   * Minimum spacer height.
   *
   * **NOTE:** the actual spacer height can be different depending on the knurl
   * nut constrains
   */
  h_min = 0,
  /*!
   * when using spacers without knurl nut, this is the wall thickness around the
   * spacers' holes
   */
  wall =1,
  /*!
   * Knurl nut thread type: either 'undef', "linear" or "spiral".
   */
  knut_type
) = let(
  pcb_bb    = fl_bb_corners(pcb),
  pcb_t     = fl_pcb_thick(pcb),
  pcb_screw = fl_screw_specs(pcb),
  holes     = fl_holes(pcb),
  knuts     = knut_type ? [for(hole=holes) let(
      screw   = fl_screw_specs(hole,default=pcb_screw),
      nominal = screw ? 2*screw_radius(screw) : 0,
      knut    = knut_type ? fl_knut_select(thread=knut_type,nominal=nominal,best=FL_KNUT_SHORTEST) : undef
    ) knut] : undef,
  h_min   = max(h_min,knuts ? max([for(knut=knuts) fl_thick(knut)+1]) : 0),
  spacers   = [for(hole=holes) let(
      screw   = fl_screw_specs(hole,default=pcb_screw),
      nominal = screw ? 2*screw_radius(screw) : 0,
      knut    = knut_type ? assert(nominal,str("screw=",screw)) fl_knut_select(thread=knut_type,nominal=nominal,best=FL_KNUT_SHORTEST) : undef
    ) fl_Spacer(h_min=h_min,d_min=fl_hole_d(hole)+wall,screw_size=nominal,knut=knut)
  ],
  xs = concat(
    [for(i=[0:len(spacers)-1]) let(
        spacer= spacers[i],
        hole = holes[i],
        spc_r = fl_spc_d(spacer)/2,
        center = fl_hole_pos(hole)
      ) center.x+spc_r],
    [for(i=[0:len(spacers)-1]) let(
        spacer= spacers[i],
        hole = holes[i],
        spc_r = fl_spc_d(spacer)/2,
        center = fl_hole_pos(hole)
      ) center.x-spc_r]
  ),
  ys = concat(
    [for(i=[0:len(spacers)-1]) let(
        spacer= spacers[i],
        hole = holes[i],
        spc_r = fl_spc_d(spacer)/2,
        center = fl_hole_pos(hole)
      ) center.y+spc_r],
    [for(i=[0:len(spacers)-1]) let(
        spacer= spacers[i],
        hole = holes[i],
        spc_r = fl_spc_d(spacer)/2,
        center = fl_hole_pos(hole)
      ) center.y-spc_r]
  ),
  // spc_height  = max([for(spacer=spacers) fl_spc_h(spacer)]),
  spc_height  = fl_spc_h(spacers[0]),
  this_bb = [[min(xs),min(ys),0],[max(xs),max(ys),spc_height+pcb_t]],
  // sums pcb holder bare bounding block with the pcb one translated of +Z(spc_height+pcb_t)
  bbox  = fl_bb_calc([this_bb,[for(point=pcb_bb) fl_transform(T(+Z(spc_height+pcb_t)), point)]])
) fl_Object(
  bbox,
  // FL_DRILL only when spacers can drill (see fl_Spacer())
  supported_verbs = concat(
    [FL_ADD,FL_ASSEMBLY,FL_BBOX,FL_LAYOUT,FL_MOUNT,FL_PAYLOAD],
    [for(spacer=spacers) if (fl_isSet(FL_DRILL,fl_supportedVerbs(spacer))) spacer] ? [FL_DRILL] : []
  ),
  others = [
  fl_pcb(value=pcb),
  fl_pcbh_spacers(value=spacers),
  fl_spc_h(value=spc_height),
  // TODO: implement through [Module
  // Literals](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/WIP#Module_Literals_/_Module_References)
]);

/*!
 * PCB holder engine.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name             | Context   | Description                                                 |
 * | ---------------- | --------- | ----------------------------------------------------------- |
 * | $fl_thickness    | Parameter | ±Z thickness for FL_DRILL, FL_LAYOUT and FL_MOUNT (see fl_canonicalThickness()) |
 * | $FL_ADD          | Root      | FL_ADD attribute                                            |
 * | $FL_ASSEMBLY     | Root      | FL_ASSEMBLY attribute                                       |
 * | $FL_DRILL        | Root      | FL_DRILL attribute                                          |
 * | $FL_MOUNT        | Root      | FL_MOUNT attribute                                          |
 * | $pcbh_screw      | Children  | currently processed screw (equal to current $hole_screw)    |
 * | $pcbh_spacer     | Children  | currently processed spacer                                  |
 * | $pcbh_upperThick | Children  | overall thickness along +Z semi-axis                        |
 * | $pcbh_verb       | Children  | currently triggering verb                                   |
 * |                  | Children  | see fl_hole_Context{} (FL_LAYOUT, FL_MOUNT)                 |
 * |                  | Children  | see fl_spacer{} Children context (FL_LAYOUT, FL_MOUNT)      |
 * |                  | Children  | see fl_vmanage{} Children context                           |
 */
module fl_pcbHolder(
  //! supported verbs: see fl_supportedVerbs(), plus FL_AXES
  verbs,
  this,
  //! when >0 a fillet is added to anchors
  fillet=0,
  //! FL_ASSEMBLY modifier: when true also PCB will be shown during FL_ASSEMBLY
  asm_all=false,
  /*!
   * FL_DRILL and FL_LAYOUT directions in floating semi-axis list.
   *
   * FIXME: currently unused, only Z semi-axes will be supported
   */
  lay_direction=[+Z,-Z],
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant,
) {
  assert(is_list(verbs)||is_string(verbs),verbs);

  // resulting spacer height
  spc_height  = fl_spc_h(this);
  pcb         = fl_pcb(this);
  pcb_t       = fl_pcb_thick(pcb);
  pcb_screw   = fl_screw_specs(pcb);
  pcb_M       = T(+Z(spc_height+pcb_t));
  pcb_bb      = fl_bb_corners(pcb);
  spcs        = fl_pcbh_spacers(this);
  // ±Z thickness in signed pair form [-Z,+Z]
  thick       = let(t=fl_canonicalThickness().z) [-t[0],t[1]];
  thickness   = abs(thick[0])+thick[1]+spc_height;
  holes       = fl_holes(pcb);

  module contextualLayout() {
    let(
      $pcbh_verb  = $this_verb
    ) fl_pcb(FL_LAYOUT,pcb)
        let(
          $pcbh_spacer      = spcs[$hole_i],
          $pcbh_screw       = $hole_screw,
          $pcbh_upperThick  = pcb_t+thick[1]
        ) children();
  }

  module do_assembly() {
    // spacers without knurl nut don't support FL_ASSEMBLY
    contextualLayout($FL_LAYOUT=$FL_ASSEMBLY)
      fl_spacer(FL_ASSEMBLY,spacer=$pcbh_spacer,fillet=fillet,anchor=[-Z],$fl_thickness=0,$fl_ignore_unsupported_verbs=true);
    if (asm_all)
      multmatrix(pcb_M)
        // pcbs without components don't support FL_ASSEMBLY
        fl_pcb(FL_DRAW,pcb,$fl_ignore_unsupported_verbs=true);
  }

  fl_vmanage(verbs, this, octant, direction) {
    if ($this_verb==FL_ADD) {
      contextualLayout($FL_LAYOUT=$FL_ADD)
        fl_spacer(spacer=$pcbh_spacer,fillet=fillet,anchor=[-Z],$fl_thickness=0);

    } else if ($this_verb==FL_ASSEMBLY) {
      do_assembly();

    } else if ($this_verb==FL_BBOX) {
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

    } else if ($this_verb==FL_DRILL) {
      contextualLayout($FL_LAYOUT=$FL_DRILL)
        fl_spacer(FL_DRILL,$pcbh_spacer);

    } else if ($this_verb==FL_LAYOUT) {
      contextualLayout()
        fl_spacer(FL_LAYOUT,$pcbh_spacer)
          children();

    } else if ($this_verb==FL_MOUNT) {
      contextualLayout($FL_LAYOUT=$FL_MOUNT)
        fl_spacer(FL_MOUNT,$pcbh_spacer)
            children();

    } else if ($this_verb==FL_PAYLOAD) {
      multmatrix(pcb_M)
        fl_bb_add(pcb_bb,$FL_ADD=$FL_PAYLOAD);
    }
  }
}

