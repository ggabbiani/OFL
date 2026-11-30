# package vitamins/usbs {#package-vitaminsusbs}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/usbs] --o|include| A2[foundation/unsafe_defs]
    A1 --o|use| A3[foundation/2d-engine]
    A1 --o|use| A4[foundation/3d-engine]
    A1 --o|use| A5[foundation/bbox-engine]
    A1 --o|use| A6[foundation/mngm-engine]
    A1 --o|use| A7[foundation/type-engine]
    A1 --o|use| A8[foundation/util]
```

NopSCADlib USB definitions wrapper.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_USB_INV {#variable-FL_USB_INV}

__Default:__

    fl_Inventory([FL_USB_TYPE_Ax1_NF_SM,FL_USB_TYPE_Ax1,FL_USB_TYPE_Ax1_NF,FL_USB_TYPE_Ax2,FL_USB_TYPE_B,FL_USB_TYPE_C,FL_USB_TYPE_uA,FL_USB_TYPE_uA_NF,])

---

### variable FL_USB_NS {#variable-FL_USB_NS}

__Default:__

    "usb"

---

### variable FL_USB_TYPE_Ax1 {#variable-FL_USB_TYPE_Ax1}

__Default:__

    let(h=6.5,v_flange_l=4.5,bar=0,l=17,w=13.25,flange_t=0.4)fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],name="FL_USB_TYPE_Ax1",engine="USB/Ax1",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=true),])

---

### variable FL_USB_TYPE_Ax1_NF {#variable-FL_USB_TYPE_Ax1_NF}

__Default:__

    let(h=6.5,l=17,w=13.25,flange_t=0.4)fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],name="FL_USB_TYPE_Ax1_NF",engine="USB/Ax1",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=false),])

---

### variable FL_USB_TYPE_Ax1_NF_SM {#variable-FL_USB_TYPE_Ax1_NF_SM}

__Default:__

    let(h=5.8,l=10,w=13.25)fl_Object([[-l,-w/2,0],[0,+w/2,h]],name="FL_USB_TYPE_Ax1_NF_SM",engine="USB/A SM",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=false),])

---

### variable FL_USB_TYPE_Ax2 {#variable-FL_USB_TYPE_Ax2}

__Default:__

    let(h=15.6,l=17,w=13.25,flange_t=0.4)fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],name="FL_USB_TYPE_Ax2",engine="USB/Ax2",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=true),])

---

### variable FL_USB_TYPE_B {#variable-FL_USB_TYPE_B}

__Default:__

    let(l=16.4,w=12.2,h=11)fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],name="FL_USB_TYPE_B",engine="USB/B",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=false),])

---

### variable FL_USB_TYPE_C {#variable-FL_USB_TYPE_C}

__Default:__

    let(l=7.35,w=8.94,h=3.26)fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],name="FL_USB_TYPE_C",engine="USB/C",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=false),])

---

### variable FL_USB_TYPE_uA {#variable-FL_USB_TYPE_uA}

__Default:__

    let(l=6,iw1=7,h=2.65,t=0.4)fl_Object([[-l/2,-(iw1+2*t)/2,0],[+l/2,+(iw1+2*t)/2,h]],name="FL_USB_TYPE_uA",engine="USB/uA",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=true),])

---

### variable FL_USB_TYPE_uA_NF {#variable-FL_USB_TYPE_uA_NF}

__Default:__

    let(l=6,iw1=7,h=2.65,t=0.4)fl_Object([[-l/2,-(iw1+2*t)/2,0],[+l/2,+(iw1+2*t)/2,h]],name="FL_USB_TYPE_uA_NF",engine="USB/uA",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],others=[fl_preferredCutouts(value=[+X]),fl_USB_flange(value=false),])

## Functions {#Functions}

---

### function fl_USB_flange {#function-fl_USB_flange}

__Syntax:__

```text
fl_USB_flange(type,value)
```

## Modules {#Modules}

---

### module fl_USB {#module-fl_USB}

__Syntax:__

    fl_USB(verbs=FL_ADD,type,cut_drift=0,cut_dirs,tongue="white",direction,octant)

USB connector engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                    |
| ------------- | --------- | ---------------------------------------------- |
| $FL_CUTOUT    | Root      | FL_CUTOUT attribute, applied to the cutout shape |
| $fl_thickness | Parameter | FL_CUTOUT thickness (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness))  |
| $fl_tolerance | Parameter | FL_CUTOUT tolerance (see [fl_canonicalTolerance()](../foundation/core.md#function-fl_canonicalTolerance))  |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT, FL_FOOTPRINT (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__cut_drift__  
translation applied to cutout (default 0)

__cut_dirs__  
FL_CUTOUT direction list. Defaults to all the 'supported' cutout directions

__tongue__  
tongue color

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


