# package artifacts/spacer {#package-artifactsspacer}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[artifacts/spacer] --o|include| A2[foundation/3d-engine]
    A1 --o|include| A3[foundation/unsafe_defs]
    A1 --o|include| A4[vitamins/knurl_nuts]
    A1 --o|use| A5[foundation/fillet]
    A1 --o|use| A6[foundation/hole-engine]
    A1 --o|use| A7[foundation/mngm-engine]
```

Spacers with optional screw and knurl nuts.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_SPC_NS {#variable-FL_SPC_NS}

__Default:__

    "spc"

namespace for spacer objects

## Functions {#Functions}

---

### function fl_Spacer {#function-fl_Spacer}

__Syntax:__

```text
fl_Spacer(h_min=0,d_min=0,screw_size=0,knut)
```

Spacer constructor.

__Parameters:__

__h_min__  
height along Z axis: knurl nut length constraints may override.
This parameter is mandatory if no knurl nut is passed.

When a knurl nut is required, this parameter is ignored if shorter than the
minimum knurl nut length + 1mm.


__d_min__  
External diameter: knurl nut constraints may override.
This parameter is mandatory if no knurl nut or screw nominal size is passed.

Knurl nuts requires a bigger hole to host screws (namely the knurl nut
physical dimension plus a minimum wall thick around). When a knurl nut is
required, this parameter is ignored if too small.


__screw_size__  
optional screw nominal ⌀, 0 if no screw. This parameter is ignored if a
knut is required.

Passing a screw size constrains the minimum external ⌀.


__knut__  
Knurl nut object.

This parameter constrains both the external ⌀ and the minimum spacer
height.



---

### function fl_spc_d {#function-fl_spc_d}

__Syntax:__

```text
fl_spc_d(type,value)
```

external ⌀ property

---

### function fl_spc_h {#function-fl_spc_h}

__Syntax:__

```text
fl_spc_h(type,value)
```

height along Z axis property

---

### function fl_spc_knut {#function-fl_spc_knut}

__Syntax:__

```text
fl_spc_knut(type,value)
```

knurl nut optional property

---

### function fl_spc_nominalScrew {#function-fl_spc_nominalScrew}

__Syntax:__

```text
fl_spc_nominalScrew(type,value)
```

nominal screw size optional property. TODO: shall this be substituted by [fl_nominal()](../foundation/core.md#function-fl_nominal)?

## Modules {#Modules}

---

### module fl_spacer {#module-fl_spacer}

__Syntax:__

    fl_spacer(verbs=FL_ADD,spacer,anchor,fillet=0,octant,direction)

Spacer engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                                          |
| -------------- | --------- | -------------------------------------------------------------------- |
| $fl_thickness  | Parameter | ±Z thickness for FL_DRILL, FL_LAYOUT and FL_MOUNT (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness)) |
| $FL_ASSEMBLY   | Root      | FL_ASSEMBLY attribute                                                |
| $FL_DRILL      | Root      | FL_DRILL attribute                                                   |
| $FL_FOOTPRINT  | Root      | FL_FOOTPRINT attribute                                               |
| $spc_director  | Children  | layout direction                                                     |
| $spc_nominal   | Children  | OPTIONAL screw nominal ⌀                                             |
| $spc_thick     | Children  | scalar thickness (always≥0) along current $spc_director              |
| $spc_thickness | Children  | overall thickness (spacer length + ±Z thickness)                     |
| $spc_h         | Children  | spacer height                                                        |
| $spc_holeR     | Children  | OPTIONAL internal hole radius                                        |
| $spc_verb      | Children  | triggered verb                                                       |
|                | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                                    |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__spacer__  
OFL spacer

__anchor__  
anchor directions in floating semi-axis list

__fillet__  
when >0 a fillet is added to anchors

__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef ([+Z,0])


