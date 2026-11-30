# package vitamins/trimpot {#package-vitaminstrimpot}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/trimpot] --o|include| A2[foundation/unsafe_defs]
    A1 --o|use| A3[foundation/3d-engine]
    A1 --o|use| A4[foundation/bbox-engine]
    A1 --o|use| A5[foundation/mngm-engine]
    A1 --o|use| A6[foundation/type-engine]
    A1 --o|use| A7[foundation/util]
```

trimpot engine file

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_TRIM_INV {#variable-FL_TRIM_INV}

__Default:__

    fl_Inventory([FL_TRIM_POT10,])

---

### variable FL_TRIM_NS {#variable-FL_TRIM_NS}

__Default:__

    "trim"

---

### variable FL_TRIM_POT10 {#variable-FL_TRIM_POT10}

__Default:__

    let(sz=[9.5,10+1.5,4.8],bbox=[[-sz.x/2,-sz.y/2-1.5/2,0],[sz.x/2,sz.y/2-1.5/2,sz.z]])fl_Object(bbox,name="ten turn trimpot",engine=FL_TRIM_NS,supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT],others=[fl_preferredCutouts(value=[-Y]),])

## Modules {#Modules}

---

### module fl_trimpot {#module-fl_trimpot}

__Syntax:__

    fl_trimpot(verbs=FL_ADD,type,cut_drift=0,cut_dirs,direction,octant)

Trimmer potentiometer engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                    |
| ------------- | --------- | ---------------------------------------------- |
| $fl_thickness | Parameter | FL_CUTOUT thickness (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness))  |
| $fl_tolerance | Parameter | FL_CUTOUT tolerance (see [fl_canonicalTolerance()](../foundation/core.md#function-fl_canonicalTolerance))  |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__cut_drift__  
translation applied to cutout (default 0)

__cut_dirs__  
FL_CUTOUT direction list. Defaults to 'preferred' cutout direction

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


