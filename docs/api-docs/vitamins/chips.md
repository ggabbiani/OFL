# package vitamins/chips {#package-vitaminschips}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/chips] --o|include| A2[foundation/unsafe_defs]
    A1 --o|use| A3[foundation/3d-engine]
    A1 --o|use| A4[foundation/mngm-engine]
    A1 --o|use| A5[foundation/type-engine]
```

Vitamin template for OpenSCAD Foundation Library.

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_CHIP_INV {#variable-FL_CHIP_INV}

__Default:__

    fl_Inventory([])

package inventory as a list of pre-defined and ready-to-use 'objects'

---

### variable FL_CHIP_NS {#variable-FL_CHIP_NS}

__Default:__

    "chip"

prefix used for namespacing

## Functions {#Functions}

---

### function fl_Chip {#function-fl_Chip}

__Syntax:__

```text
fl_Chip(bbox,name,description,colour="darkslategrey",others)
```

Chip constructor.

Supported verbs are FL_ADD, FL_BBOX and FL_CUTOUT (plus FL_AXES).


__Parameters:__

__description__  
optional description


## Modules {#Modules}

---

### module fl_chip {#module-fl_chip}

__Syntax:__

    fl_chip(verbs=FL_ADD,type,cut_drift=0,cut_dirs,octant,direction)

Chip engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                    |
| ------------- | --------- | ---------------------------------------------- |
| $fl_tolerance | Parameter | FL_CUTOUT tolerance (see [fl_canonicalTolerance()](../foundation/core.md#function-fl_canonicalTolerance))  |
| $FL_BBOX      | Root      | FL_BBOX attribute                              |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__cut_drift__  
translation applied to cutout

__cut_dirs__  
FL_CUTOUT direction list. Defaults to 'supported' cutout direction

__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])


