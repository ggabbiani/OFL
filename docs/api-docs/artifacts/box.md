# package artifacts/box {#package-artifactsbox}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[artifacts/box] --o|include| A2[artifacts/spacer]
    A1 --o|include| A3[vitamins/countersinks]
    A1 --o|include| A4[vitamins/knurl_nuts]
    A1 --o|include| A5[vitamins/screw]
    A1 --o|use| A6[artifacts/profiles-engine]
    A1 --o|use| A7[foundation/fillet]
    A1 --o|use| A8[foundation/mngm-engine]
    A1 --o|use| A9[foundation/util]
```

Box artifact engine.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Modules {#Modules}

---

### module fl_box {#module-fl_box}

__Syntax:__

    fl_box(verbs=FL_ADD,xsize,isize,pload,thick,radius,parts="all",tolerance=0.3,material_upper,material_lower,fillet=true,lay_octant,fastenings=["linear",3],direction,octant)

Engine for generating boxes.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                                          |
| -------------- | --------- | -------------------------------------------------------------------- |
| $FL_MOUNT      | Root      | FL_MOUNT attribute                                                   |
|                | Parameter | see [fl_vloop{}](../foundation/3d-engine.md#module-fl_vloop)                                                       |
| $box_materials | Children  | FL_LAYOUT list of used materials [«material_lower»,«material_upper»] |
|                | Children  | see [fl_vloop{}](../foundation/3d-engine.md#module-fl_vloop)                                                       |

TODO: external function returning the resulting bounding box having the
payload as input (and vice versa?)


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_ASSEMBLY, FL_BBOX, FL_LAYOUT, FL_MOUNT, FL_PAYLOAD

__xsize__  
external dimensions

__isize__  
internal dimensions

__pload__  
payload bounding box

__thick__  
sheet thickness

__radius__  
fold internal radius (square if undef)

__parts__  
"all","upper","lower"

__material_upper__  
upper side color

__material_lower__  
lower side color

__lay_octant__  
payload octant for content positioning


__fastenings__  
Specifications for the fastenings of the upper part to the lower in
[«knurl nut thread type»,«screw nominal size»] format with:

  - «knurl nut thread type»: either "linear" or "spiral".
  - «screw nominal size»   : countersink screw nominal size


__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


