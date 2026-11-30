# package vitamins/hdmi {#package-vitaminshdmi}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/hdmi] --o|include| A2[foundation/util]
    A1 --o|use| A3[foundation/3d-engine]
    A1 --o|use| A4[foundation/bbox-engine]
    A1 --o|use| A5[foundation/mngm-engine]
```

NopSCADlib HDMI engine wrapper.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_HDMI_INV {#variable-FL_HDMI_INV}

__Default:__

    fl_Inventory([FL_HDMI_TYPE_A,FL_HDMI_TYPE_C,FL_HDMI_TYPE_D])

---

### variable FL_HDMI_NS {#variable-FL_HDMI_NS}

__Default:__

    "hdmi"

---

### variable FL_HDMI_TYPE_A {#variable-FL_HDMI_TYPE_A}

__Default:__

    fl_hdmi_new(["hdmi_full","HDMI socket",12,14,10,3,4.5,6.5,0.5])

---

### variable FL_HDMI_TYPE_C {#variable-FL_HDMI_TYPE_C}

__Default:__

    fl_hdmi_new(["hdmi_mini","Mini HDMI socket",7.5,10.5,8.3,1.28,2.5,3.2,0.35])

---

### variable FL_HDMI_TYPE_D {#variable-FL_HDMI_TYPE_D}

__Default:__

    fl_hdmi_new(["hdmi_micro","Micro HDMI socket",8.5,5.9,4.43,1.4,2.3,3,0.3])

## Functions {#Functions}

---

### function fl_hdmi_new {#function-fl_hdmi_new}

__Syntax:__

```text
fl_hdmi_new(nop)
```

## Modules {#Modules}

---

### module fl_hdmi {#module-fl_hdmi}

__Syntax:__

    fl_hdmi(verbs=FL_ADD,type,cut_drift=0,cut_dirs,octant,direction)

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                                      |
| ------------- | --------- | ---------------------------------------------------------------- |
| $fl_thickness | Parameter | thickness in FL_CUTOUT (see [variable FL_CUTOUT](../foundation/core.md#variable-FL_CUTOUT))                  |
| $fl_tolerance | Parameter | tolerance in FL_CUTOUT and FL_FOOTPRINT (see [variable FL_CUTOUT](../foundation/core.md#variable-FL_CUTOUT) and [variable FL_FOOTPRINT](../foundation/core.md#variable-FL_FOOTPRINT)) |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT, FL_FOOTPRINT (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__cut_drift__  
translation applied to cutout

__cut_dirs__  
Cutout direction list in floating semi-axis list (see also [fl_tt_isAxisList()](../foundation/traits-engine.md#function-fl_tt_isAxisList)).

Example:

    cut_dirs=[+X,+Z]

in this case the cutout is performed along +X and +Z.



__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])


