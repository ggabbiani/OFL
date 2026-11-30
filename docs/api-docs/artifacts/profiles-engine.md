# package artifacts/profiles-engine {#package-artifactsprofiles-engine}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[artifacts/profiles-engine] --o|include| A2[foundation/label]
```

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Modules {#Modules}

---

### module fl_bentPlate {#module-fl_bentPlate}

__Syntax:__

    fl_bentPlate(verbs=FL_ADD,type,radius,size,material,thick,octant,direction)

Engine for generating bent plates.

See also https://metalfabricationsvcs.com/products/bent-plate/

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name | Context   | Description    |
| ---- | --------- | -------------- |
|      | Parameter | see [fl_vloop{}](../foundation/3d-engine.md#module-fl_vloop) |


__Parameters:__

__verbs__  
supported verbs : FL_ADD,FL_AXES,FL_BBOX]

__type__  
"L" or "U"

__radius__  
fold internal radius (square if undef)

__size__  
dimensioni del profilato [w,h,d]. Uno scalare s indica [s,s,s]

__material__  
actually a color

__thick__  
sheet thickness

__octant__  
when undef native positioning (see [variable FL_O](../foundation/core.md#variable-FL_O)) is used

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Z])


---

### module fl_profile {#module-fl_profile}

__Syntax:__

    fl_profile(verbs=FL_ADD,type,radius,size,material,thick,octant,direction)

Engine for generating profiles.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name | Context   | Description    |
| ---- | --------- | -------------- |
|      | Parameter | see [fl_vloop{}](../foundation/3d-engine.md#module-fl_vloop) |


__Parameters:__

__verbs__  
supported verbs : FL_ADD,FL_AXES,FL_BBOX]

__type__  
"E","L","T" and "U"

__radius__  
external radius (square if undef)

__material__  
actually a color

__octant__  
when undef native positioning (see [variable FL_O](../foundation/core.md#variable-FL_O)) is used

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Z])


