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
    A1 --o|use| A9[foundation/type-engine]
    A1 --o|use| A10[foundation/util]
```

Box artifact engine.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_BOX_CLEARANCE {#variable-FL_BOX_CLEARANCE}

__Default:__

    0.3

gap between upper and lower parts when $fl_clearance is undef

---

### variable FL_NS_BOX {#variable-FL_NS_BOX}

__Default:__

    "box"

Box namespace

## Functions {#Functions}

---

### function fl_Box {#function-fl_Box}

__Syntax:__

```text
fl_Box(xsize,isize,pload,thick,radius,fillet=true,fastenings=["linear",3])
```

Box constructor.

The box size is defined by exactly one among «xsize», «isize» and
«pload». The resulting object bounding box is the external one, while its
payload is the space available for the content.

The gap between upper and lower parts is not a property: it is read from
the $fl_clearance parameter context by [fl_box{}](#module-fl_box). Since it affects either
the bounding box or the payload (depending on how the size is defined),
both are function literals evaluated when retrieved (see [fl_bb_corners()](../foundation/bbox-engine.md#function-fl_bb_corners)
and [fl_payload()](../foundation/core.md#function-fl_payload)): they must be read with the same $fl_clearance passed to
[fl_box{}](#module-fl_box).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                                                  |
| -------------- | --------- | ---------------------------------------------------------------------------- |
| $fl_clearance  | Parameter | read when bounding box and payload are retrieved, not at construction time  |

TODO: external function returning the resulting bounding box having the
payload as input (and vice versa?)


__Parameters:__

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

__fillet__  
when true fillets are inserted where needed

__fastenings__  
Specifications for the fastenings of the upper part to the lower in
[«knurl nut thread type»,«screw nominal size»] format with:

  - «knurl nut thread type»: either "linear" or "spiral".
  - «screw nominal size»   : countersink screw nominal size



---

### function fl_box_fastenings {#function-fl_box_fastenings}

__Syntax:__

```text
fl_box_fastenings(type,value)
```

fastenings in [«knurl nut thread type»,«screw nominal size»] format

---

### function fl_box_fillet {#function-fl_box_fillet}

__Syntax:__

```text
fl_box_fillet(type,value)
```

boolean: fillets inserted where needed

---

### function fl_box_radius {#function-fl_box_radius}

__Syntax:__

```text
fl_box_radius(type,value)
```

fold internal radius (square if undef)

---

### function fl_box_thick {#function-fl_box_thick}

__Syntax:__

```text
fl_box_thick(type,value)
```

sheet thickness

## Modules {#Modules}

---

### module fl_box {#module-fl_box}

__Syntax:__

    fl_box(verbs=FL_ADD,this,parts="all",material_upper,material_lower,lay_octant,direction,octant)

Box engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                                          |
| -------------- | --------- | -------------------------------------------------------------------- |
| $FL_MOUNT      | Root      | FL_MOUNT attribute                                                   |
| $fl_clearance  | Parameter | gap between upper and lower parts (default FL_BOX_CLEARANCE)         |
| $box_materials | Children  | FL_LAYOUT list of used materials [«material_lower»,«material_upper»] |
|                | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                                    |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__this__  
box object built by [fl_Box()](#function-fl_Box)

__parts__  
"all","upper","lower"

__material_upper__  
upper side color

__material_lower__  
lower side color

__lay_octant__  
payload octant for content positioning

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


