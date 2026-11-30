# package vitamins/sd {#package-vitaminssd}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/sd] --o|use| A2[foundation/3d-engine]
    A1 --o|use| A3[foundation/bbox-engine]
    A1 --o|use| A4[foundation/mngm-engine]
    A1 --o|use| A5[foundation/type-engine]
    A1 --o|use| A6[foundation/util]
```

Secure Digital flash memory card for OpenSCAD Foundation Library.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_SD_INV {#variable-FL_SD_INV}

__Default:__

    fl_Inventory([FL_SD_MOLEX_uSD_SOCKET])

sd inventory

---

### variable FL_SD_MOLEX_uSD_SOCKET {#variable-FL_SD_MOLEX_uSD_SOCKET}

__Default:__

    let(size=[13,11.5,1.28])fl_Object([[-size.x/2,-size.y/2,0],[+size.x/2,+size.y/2,+size.z]],name="FL_SD_MOLEX_uSD_SOCKET",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT],others=[fl_preferredCutouts(value=[-FL_Y]),])

---

### variable FL_SD_NS {#variable-FL_SD_NS}

__Default:__

    "sd"

sd namespace

## Modules {#Modules}

---

### module fl_sd_usocket {#module-fl_sd_usocket}

__Syntax:__

    fl_sd_usocket(verbs=FL_ADD,type,cut_drift=0,cut_dirs,direction,octant)

micro SD socket

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                    |
| ------------- | --------- | ---------------------------------------------- |
| $fl_thickness | Parameter | FL_CUTOUT thickness (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness))  |
| $fl_tolerance | Parameter | FL_CUTOUT tolerance (see [fl_canonicalTolerance()](../foundation/core.md#function-fl_canonicalTolerance))  |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__type__  
Secure Digital flash memory card socket type

__cut_drift__  
translation applied to cutout

__cut_dirs__  
FL_CUTOUT direction list. Defaults to 'preferred' cutout direction

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


