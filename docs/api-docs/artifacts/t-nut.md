# package artifacts/t-nut {#package-artifactst-nut}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[artifacts/t-nut] --o|include| A2[foundation/dimensions]
    A1 --o|include| A3[foundation/unsafe_defs]
    A1 --o|include| A4[vitamins/screw]
    A1 --o|use| A5[foundation/3d-engine]
    A1 --o|use| A6[foundation/bbox-engine]
    A1 --o|use| A7[foundation/hole-engine]
    A1 --o|use| A8[foundation/mngm-engine]
```

T-slot nut engine for OpenSCAD Foundation Library.

T-slot nuts are used with
[T-slot structural framing](https://en.wikipedia.org/wiki/T-slot_structural_framing)
to build a variety of industrial structures and machines.

T-slot nut are not to be confused with [T-nuts](https://en.wikipedia.org/wiki/T-nut).

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_TNUT_INV {#variable-FL_TNUT_INV}

__Default:__

    fl_Inventory([FL_TNUT_M3_CS,FL_TNUT_M4_CS,FL_TNUT_M5_CS,FL_TNUT_M6_CS])

---

### variable FL_TNUT_M3_CS {#variable-FL_TNUT_M3_CS}

__Default:__

    fl_TNut(name="FL_TNUT_M3_CS",opening=6,size=[10,20],thickness=[1,1,2],nop_screw=M3_cs_cap_screw)

---

### variable FL_TNUT_M3_SM {#variable-FL_TNUT_M3_SM}

__Default:__

    fl_TNut(name="FL_TNUT_M3_SM",opening=6,size=[10,20],thickness=[2,1,2],nop_screw=M3_cs_cap_screw)

---

### variable FL_TNUT_M4_CS {#variable-FL_TNUT_M4_CS}

__Default:__

    fl_TNut(name="FL_TNUT_M4_CS",opening=6,size=[10,20],thickness=[1,1.7,2],nop_screw=M4_cs_cap_screw)

---

### variable FL_TNUT_M5_CS {#variable-FL_TNUT_M5_CS}

__Default:__

    fl_TNut(name="FL_TNUT_M5_CS",opening=6,size=[10,20],thickness=[1,2.2,1.5],nop_screw=M5_cs_cap_screw)

---

### variable FL_TNUT_M6_CS {#variable-FL_TNUT_M6_CS}

__Default:__

    fl_TNut(name="FL_TNUT_M6_CS",opening=8,size=[18.6,20],thickness=[1.9,1.3,5.3],nop_screw=M6_cs_cap_screw)

---

### variable FL_TNUT_NS {#variable-FL_TNUT_NS}

__Default:__

    "tnut"

namespace

## Functions {#Functions}

---

### function fl_TNut {#function-fl_TNut}

__Syntax:__

```text
fl_TNut(opening,size,thickness,nop_screw,knut=false,holes,name)
```

Constructor returning a T-slot nut.

__TOP VIEW__:

![Front view](800x600/fig_tnut_top_view.png)

__RIGHT VIEW__:

![Right view](800x600/fig_tnut_right_view.png)


__Parameters:__

__opening__  
the opening of the T-slot

__size__  
2d size in the form [width (X size), length (Z size)], the height (Y size)
being calculated from «thickness».

The resulting bounding box is: `[width, ∑ thickness, length]`


__thickness__  
section heights passed as `[wall,base,cone]` thicknesses


__nop_screw__  
an optional screw determining a hole

__knut__  
eventual knurl nut

__holes__  
list of user defined holes usually positioned on the 'opening' side

__name__  
optional name


---

### function fl_tnut_height {#function-fl_tnut_height}

__Syntax:__

```text
fl_tnut_height(type,value)
```

The height of a t-nut decomposed in its three components: wall, base, cone.

The sum of the three components is always equal to the [fl_height()](../foundation/core.md#function-fl_height) of the
t-nut, so conforming to the following assertion
`assert(fl_accum(fl_tnut_height(tnut))==fl_height(tnut))`


---

### function fl_tnut_select {#function-fl_tnut_select}

__Syntax:__

```text
fl_tnut_select(inventory=FL_TNUT_INV,nop_screw,nominal,best=function(matches)matches[0])
```

Selects the T-slot nuts from an inventory matching the screw or a generic
nominal ⌀. When the «best» function literal is defined, it is applied to the
result for further filtering.


__Parameters:__

__nop_screw__  
screw specs to fit into

__nominal__  
nominal ⌀

__best__  
function literal to select the best match (defaults to the first match)

:memo: **NOTE:** when undefined the result is always a list of all matching T-slot
nuts. Otherwise the result type (list or single nut) depends on the
implementation of the provided function literal.



## Modules {#Modules}

---

### module fl_tnut {#module-fl_tnut}

__Syntax:__

    fl_tnut(verbs=FL_ADD,type,tolerance=0,octant,direction)

T-slot nut engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                                    |
| ------------- | --------- | -------------------------------------------------------------- |
| $fl_thickness | Parameter | thickness along the hole normal (+Y) for FL_DRILL and FL_MOUNT |
| $FL_ADD       | Root      | FL_ADD attribute                                               |
| $FL_ASSEMBLY  | Root      | FL_ASSEMBLY attribute                                          |
| $FL_DRILL     | Root      | FL_DRILL attribute                                             |
| $FL_MOUNT     | Root      | FL_MOUNT attribute                                             |
|               | Children  | see [fl_hole_Context{}](../foundation/hole-engine.md#module-fl_hole_Context) (FL_ASSEMBLY, FL_LAYOUT)                 |
|               | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                              |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__tolerance__  
tolerances added to [nut, hole] dimensions

tolerance=x means [x,x]

:memo: **NOTE:** this parameter is not replaced by $fl_tolerance because of its
double meaning (one value for the nut, one for the hole): $fl_tolerance
is a scalar. Harmonizing it would mean reducing «tolerance» to a scalar
too.


__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef ([+Z,0])


