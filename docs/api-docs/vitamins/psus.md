# package vitamins/psus {#package-vitaminspsus}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/psus] --o|include| A2[foundation/grid]
    A1 --o|include| A3[foundation/unsafe_defs]
    A1 --o|include| A4[vitamins/screw]
    A1 --o|use| A5[foundation/hole-engine]
    A1 --o|use| A6[foundation/mngm-engine]
    A1 --o|use| A7[foundation/util]
```

PSU vitamin definitions.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_PSU_INV {#variable-FL_PSU_INV}

__Default:__

    fl_Inventory([FL_PSU_MeanWell_RS_25_5,FL_PSU_MeanWell_RS_15_5,])

---

### variable FL_PSU_MeanWell_RS_15_5 {#variable-FL_PSU_MeanWell_RS_15_5}

__Default:__

    let(size=[51,62.5,28],pcb_t=1.6,t=1,term_ways=5,term_step=7.62,term_esz=[1.62,11,12],bbox=[[-size.x/2,-term_esz.y,0],[+size.x/2,size.y,size.z],])fl_Object(bbox,name="PSU MeanWell RS-15-5 15W 5V 3A",engine=FL_PSU_NS,supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_DRILL,FL_LAYOUT,FL_MOUNT],others=[fl_preferredCutouts(value=[-Y]),fl_screw_specs(value=M3_cs_cap_screw),["pcb thickness",pcb_t],["terminal screw",M3_pan_screw],["terminal ways",term_ways],["terminal step",term_step],["terminal edge size",term_esz],["grid diameter",4.4],["grid diagonal delta",1.6],["grid thickness",t],["grid surfaces",[[-FL_X,[size.z,size.y,t]],[+FL_Z,[size.x,size.y,t]],[+FL_Y,[size.x,size.z,t]],[-FL_Y,[size.x,9,t]],[+FL_X,[size.z,size.y,t]],[-FL_Z,[size.x,size.y,t]],]],fl_holes(value=[fl_Hole([size.x/2,11.9,15.1],3,+X,pcb_t),fl_Hole([size.x/2,size.x,15.1],3,+X,pcb_t),fl_Hole([0,8.75,0],3,-Z,pcb_t),fl_Hole([0,47.85,0],3,-Z,pcb_t),fl_Hole([-size.x/2+6.2,size.y,10],3,+Y,pcb_t),]),fl_vendor(value=[["Amazon","https://www.amazon.it/gp/product/B00MWQD43U/"],]),])

---

### variable FL_PSU_MeanWell_RS_25_5 {#variable-FL_PSU_MeanWell_RS_25_5}

__Default:__

    let(size=[51,78,28],pcb_t=1.6,t=1,term_ways=5,term_step=7.62,term_esz=[1.62,11,12],bbox=[[-size.x/2,-term_esz.y,0],[+size.x/2,size.y,size.z],])fl_Object(bbox,name="PSU MeanWell RS-25-5 25W 5V 5A",engine=FL_PSU_NS,supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_DRILL,FL_LAYOUT,FL_MOUNT],others=[fl_preferredCutouts(value=[-Y]),fl_screw_specs(value=M3_cs_cap_screw),["pcb thickness",pcb_t],["terminal screw",M3_pan_screw],["terminal ways",term_ways],["terminal step",term_step],["terminal edge size",term_esz],["grid diameter",4.4],["grid diagonal delta",1.6],["grid thickness",t],["grid surfaces",[[-FL_X,[size.z,size.y,t]],[+FL_Z,[size.x,size.y,t]],[+FL_Y,[size.x,size.z,t]],[-FL_Y,[size.x,9,t]],[+FL_X,[size.z,size.y,t]],[-FL_Z,[size.x,size.y,t]],]],fl_holes(value=[fl_Hole([25.5,8.75,14],3,+X,pcb_t),fl_Hole([25.5,75,14],3,+X,pcb_t),fl_Hole([0,12,0],3,-Z,pcb_t),fl_Hole([0,67,0],3,-Z,pcb_t),fl_Hole([-size.x/2+6.2,size.y,10],3,+Y,pcb_t),]),fl_vendor(value=[["Amazon","https://www.amazon.it/gp/product/B00MWQDAMU/"],]),])

---

### variable FL_PSU_NS {#variable-FL_PSU_NS}

__Default:__

    "psu"

namespace for PSU engine

## Modules {#Modules}

---

### module fl_psu {#module-fl_psu}

__Syntax:__

    fl_psu(verbs,type,lay_direction=[+X,+Y,-Z],cut_drift=0,cut_dirs,direction,octant)

PSU engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name             | Context   | Description                                                       |
| ---------------- | --------- | ----------------------------------------------------------------- |
| $fl_thickness    | Parameter | Used during FL_CUTOUT, FL_DRILL and FL_MOUNT (see also [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness)) |
| $fl_tolerance    | Parameter | Used during FL_CUTOUT (see [fl_canonicalTolerance()](../foundation/core.md#function-fl_canonicalTolerance))                   |
|                  | Children  | see [fl_hole_Context{}](../foundation/hole-engine.md#module-fl_hole_Context) (FL_LAYOUT)                                 |
|                  | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                                 |


__Parameters:__

__verbs__  
MANDATORY verb or list of verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__type__  
MANDATORY

__lay_direction__  
FL_LAYOUT directions in floating semi-axis list form

__cut_drift__  
translation applied to cutout (default 0)

__cut_dirs__  
Cutout direction list in floating semi-axis list (see also
[fl_tt_isAxisList()](../foundation/traits-engine.md#function-fl_tt_isAxisList)). The only supported direction is -Y (the terminal
side), the cutout being the terminal block section.

Example:

    cut_dirs=[-Y,+Z]

the cutout is performed along -Y only (+Z is not supported).

    cut_dirs=undef

the cutout is performed along all the supported directions (i.e. -Y).

    cut_dirs=[]

no cutout is performed.


__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


