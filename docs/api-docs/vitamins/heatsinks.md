# package vitamins/heatsinks {#package-vitaminsheatsinks}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/heatsinks] --o|include| A2[foundation/core]
    A1 --o|use| A3[foundation/3d-engine]
    A1 --o|use| A4[foundation/bbox-engine]
    A1 --o|use| A5[foundation/mngm-engine]
    A1 --o|use| A6[foundation/type-engine]
```

Heatsinks definition file.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_HS_INV {#variable-FL_HS_INV}

__Default:__

    fl_Inventory([FL_HS_PIMORONI_TOP,FL_HS_PIMORONI_BOTTOM,FL_HS_KHADAS])

---

### variable FL_HS_KHADAS {#variable-FL_HS_KHADAS}

__Default:__

    let(Zs=2,Zh=1,Zf=5.45,Zt=2.2)fl_Object(name="KHADAS VIM SBC Heatsink",engine="Khadas",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],bbox=[[0.5,-49.57,0],[81.49,-0.49,Zs+Zh+Zf],],others=[fl_screw(value=M2_cap_screw),fl_dxf(value="vitamins/hs-khadas.dxf"),fl_preferredCutouts(value=[+Z]),fl_property(key="separator height",value=Zs),fl_property(key="heatsink height",value=Zh),fl_property(key="fin height",value=Zf),fl_property(key="tooth height",value=Zt)])

---

### variable FL_HS_NS {#variable-FL_HS_NS}

__Default:__

    "hs"

namespace

---

### variable FL_HS_PIMORONI_BOTTOM {#variable-FL_HS_PIMORONI_BOTTOM}

__Default:__

    let(Tbase=2,Tfluting=2.3,Tholders=3,Tchamfer=2.3,size=[56,87,Tbase+Tfluting+Tholders])fl_Object(name="PIMORONI Raspberry Pi 4 Heatsink Case - bottom",engine="Pimoroni",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],bbox=[[-size.x/2,0,-size.z],[+size.x/2,size.y,0],],others=[fl_screw(value=M2p5_cap_screw),fl_dxf(value="vitamins/pimoroni.dxf"),fl_vendor(value=[["Amazon","https://www.amazon.it/gp/product/B082Y21GX5/"],]),fl_preferredCutouts(value=[+Y]),["corner radius",3],["chamfer thickness",Tchamfer],["base thickness",Tbase],["fluting thickness",Tfluting],["holders thickness",Tholders],["part","bottom"]])

---

### variable FL_HS_PIMORONI_TOP {#variable-FL_HS_PIMORONI_TOP}

__Default:__

    let(Tbase=1.5,Tfluting=8.6,Tholders=5.5,Tchamfer=2.3,size=[56,70,Tbase+Tfluting+Tholders])fl_Object(name="PIMORONI Raspberry Pi 4 Heatsink Case - top",engine="Pimoroni",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],bbox=[[-size.x/2,0,0],[+size.x/2,size.y,size.z],],others=[fl_screw(value=M2p5_cap_screw),fl_dxf(value="vitamins/pimoroni.dxf"),fl_vendor(value=[["Amazon","https://www.amazon.it/gp/product/B082Y21GX5/"],]),fl_preferredCutouts(value=[+Z]),["corner radius",3],["chamfer thickness",Tchamfer],["base thickness",Tbase],["fluting thickness",Tfluting],["holders thickness",Tholders],["part","top"]])

## Modules {#Modules}

---

### module fl_heatsink {#module-fl_heatsink}

__Syntax:__

    fl_heatsink(verbs=FL_ADD,type,cut_drift=0,cut_dirs,octant,direction)

Common wrapper for different heat sink model engines.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                                      |
| ------------- | --------- | ---------------------------------------------------------------- |
| $fl_thickness | Parameter | thickness in FL_CUTOUT (see [variable FL_CUTOUT](../foundation/core.md#variable-FL_CUTOUT))                  |
| $fl_tolerance | Parameter | tolerance in FL_CUTOUT and FL_FOOTPRINT (see [variable FL_CUTOUT](../foundation/core.md#variable-FL_CUTOUT) and [variable FL_FOOTPRINT](../foundation/core.md#variable-FL_FOOTPRINT)) |
| $FL_BBOX      | Root      | FL_BBOX attribute                                                |
| $FL_CUTOUT    | Root      | FL_CUTOUT attribute, applied to the cutout footprint             |
| $FL_FOOTPRINT | Root      | FL_FOOTPRINT attribute                                           |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__cut_drift__  
translation applied to cutout (default 0)

__cut_dirs__  
Cutout direction list in floating semi-axis list (see also [fl_tt_isAxisList()](../foundation/traits-engine.md#function-fl_tt_isAxisList)).

__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])


