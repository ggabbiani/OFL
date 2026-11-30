# package artifacts/pcb_holder {#package-artifactspcb_holder}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[artifacts/pcb_holder] --o|include| A2[artifacts/spacer]
    A1 --o|include| A3[vitamins/pcbs]
    A1 --o|use| A4[foundation/bbox-engine]
    A1 --o|use| A5[foundation/mngm-engine]
```

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Functions {#Functions}

---

### function fl_PCBHolder {#function-fl_PCBHolder}

__Syntax:__

```text
fl_PCBHolder(pcb,h_min=0,wall=1,knut_type)
```

Hole driven PCB holder constructor

TODO: set PCB holder namespace as 'engine' property


__Parameters:__

__pcb__  
PCB to be held

__h_min__  
Minimum spacer height.

:memo: **NOTE:** the actual spacer height can be different depending on the knurl
nut constrains


__wall__  
when using spacers without knurl nut, this is the wall thickness around the
spacers' holes


__knut_type__  
Knurl nut thread type: either 'undef', "linear" or "spiral".



---

### function fl_pcbh_spacers {#function-fl_pcbh_spacers}

__Syntax:__

```text
fl_pcbh_spacers(type,value)
```

## Modules {#Modules}

---

### module fl_pcbHolder {#module-fl_pcbHolder}

__Syntax:__

    fl_pcbHolder(verbs,this,fillet=0,asm_all=false,lay_direction=[+Z,-Z],direction,octant)

PCB holder engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name             | Context   | Description                                                 |
| ---------------- | --------- | ----------------------------------------------------------- |
| $fl_thickness    | Parameter | ±Z thickness for FL_DRILL, FL_LAYOUT and FL_MOUNT (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness)) |
| $FL_ADD          | Root      | FL_ADD attribute                                            |
| $FL_ASSEMBLY     | Root      | FL_ASSEMBLY attribute                                       |
| $FL_DRILL        | Root      | FL_DRILL attribute                                          |
| $FL_MOUNT        | Root      | FL_MOUNT attribute                                          |
| $pcbh_screw      | Children  | currently processed screw (equal to current $hole_screw)    |
| $pcbh_spacer     | Children  | currently processed spacer                                  |
| $pcbh_upperThick | Children  | overall thickness along +Z semi-axis                        |
| $pcbh_verb       | Children  | currently triggering verb                                   |
|                  | Children  | see [fl_hole_Context{}](../foundation/hole-engine.md#module-fl_hole_Context) (FL_LAYOUT, FL_MOUNT)                 |
|                  | Children  | see [fl_spacer{}](spacer.md#module-fl_spacer) Children context (FL_LAYOUT, FL_MOUNT)      |
|                  | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                           |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__fillet__  
when >0 a fillet is added to anchors

__asm_all__  
FL_ASSEMBLY modifier: when true also PCB will be shown during FL_ASSEMBLY

__lay_direction__  
FL_DRILL and FL_LAYOUT directions in floating semi-axis list.

FIXME: currently unused, only Z semi-axes will be supported


__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


