# package vitamins/fans {#package-vitaminsfans}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/fans] --o|include| A2[foundation/unsafe_defs]
    A1 --o|use| A3[foundation/3d-engine]
    A1 --o|use| A4[foundation/bbox-engine]
    A1 --o|use| A5[foundation/type-engine]
```

NopSCADlib fan wrapper library. This library wraps NopSCADlib fan instances
into the OFL APIs.

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_FAN_120x25 {#variable-FL_FAN_120x25}

__Default:__

    fl_Fan(fan120x25)

---

### variable FL_FAN_17x8 {#variable-FL_FAN_17x8}

__Default:__

    fl_Fan(fan17x8)

---

### variable FL_FAN_25x10 {#variable-FL_FAN_25x10}

__Default:__

    fl_Fan(fan25x10)

---

### variable FL_FAN_30x10 {#variable-FL_FAN_30x10}

__Default:__

    fl_Fan(fan30x10)

---

### variable FL_FAN_40x11 {#variable-FL_FAN_40x11}

__Default:__

    fl_Fan(fan40x11)

---

### variable FL_FAN_50x15 {#variable-FL_FAN_50x15}

__Default:__

    fl_Fan(fan50x15)

---

### variable FL_FAN_60x15 {#variable-FL_FAN_60x15}

__Default:__

    fl_Fan(fan60x15)

---

### variable FL_FAN_60x25 {#variable-FL_FAN_60x25}

__Default:__

    fl_Fan(fan60x25)

---

### variable FL_FAN_70x15 {#variable-FL_FAN_70x15}

__Default:__

    fl_Fan(fan70x15)

---

### variable FL_FAN_80x25 {#variable-FL_FAN_80x25}

__Default:__

    fl_Fan(fan80x25)

---

### variable FL_FAN_80x38 {#variable-FL_FAN_80x38}

__Default:__

    fl_Fan(fan80x38)

---

### variable FL_FAN_INV {#variable-FL_FAN_INV}

__Default:__

    fl_Inventory([FL_FAN_17x8,FL_FAN_25x10,FL_FAN_30x10,FL_FAN_40x11,FL_FAN_50x15,FL_FAN_60x15,FL_FAN_60x25,FL_FAN_70x15,FL_FAN_80x25,FL_FAN_80x38,FL_FAN_120x25,])

package inventory as a list of pre-defined and ready-to-use 'objects'

---

### variable FL_FAN_NAMES {#variable-FL_FAN_NAMES}

__Default:__

    [for(fan=FL_FAN_INV)fl_name(fan)]

inventory item names

---

### variable FL_FAN_NS {#variable-FL_FAN_NS}

__Default:__

    "fan"

prefix used for namespacing

## Functions {#Functions}

---

### function fl_Fan {#function-fl_Fan}

__Syntax:__

```text
fl_Fan(nop,description)
```

Wraps a nop fan inside the corresponding OFL instance. The [fl_nominal()](../foundation/core.md#function-fl_nominal) is
equal to its diameter.


__Parameters:__

__description__  
optional description


---

### function fl_fan_screw {#function-fl_fan_screw}

__Syntax:__

```text
fl_fan_screw(type)
```

Unwraps the nop screw from the OFL fan instance.

:memo: **NOTE:** the returned value is a **NopSCADlib** list.


## Modules {#Modules}

---

### module fl_fan {#module-fl_fan}

__Syntax:__

    fl_fan(verbs=FL_ADD,this,octant,direction)

OFL fan module.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                                   |
| -------------- | --------- | ------------------------------------------------------------- |
| $fl_thickness  | Parameter | ±Z thickness for FL_DRILL, FL_LAYOUT and FL_MOUNT (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness)) |
| $FL_BBOX       | Root      | FL_BBOX attribute                                             |
| $FL_FOOTPRINT  | Root      | FL_FOOTPRINT attribute                                        |
| $fan_director  | Children  | FL_LAYOUT direction axis                                      |
| $fan_direction | Children  | FL_LAYOUT direction in [$fan_director,0] form                 |
| $fan_thick     | Children  | FL_LAYOUT non negative scalar expressing the current child invocation thickness |
| $fan_verb      | Children  | FL_LAYOUT current child invocation verb                       |
|                | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                             |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_DRILL, FL_FOOTPRINT, FL_LAYOUT, FL_MOUNT (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction [+Z,0] when undef


