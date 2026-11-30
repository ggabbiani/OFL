# package vitamins/magnets {#package-vitaminsmagnets}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/magnets] --o|include| A2[foundation/3d-engine]
    A1 --o|include| A3[vitamins/countersinks]
    A1 --o|include| A4[vitamins/screw]
    A1 --o|use| A5[foundation/mngm-engine]
```

Magnets definitions.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_MAG_D10x5 {#variable-FL_MAG_D10x5}

__Default:__

    fl_Magnet(name="mag_d10x5",description="magnet d10x5mm",d=10,thick=5,vendors=[["Amazon","https://www.amazon.it/gp/product/B017W7J0TA/"],])

---

### variable FL_MAG_INV {#variable-FL_MAG_INV}

__Default:__

    fl_Inventory([FL_MAG_M3_CS_D10x2,FL_MAG_D10x5,FL_MAG_M3_CS_D10x5,FL_MAG_M4_CS_D10x5,FL_MAG_M4_CS_D32x6,FL_MAG_RECT_10x5x1,FL_MAG_RECT_10x5x2,])

---

### variable FL_MAG_M3_CS_D10x2 {#variable-FL_MAG_M3_CS_D10x2}

__Default:__

    fl_Magnet(name="mag_M3_cs_d10x2",description="M3 countersink magnet d10x2mm 1.2kg",d=10,thick=2,cs=FL_CS_UNI_M3,csh=2,nop_screw=M3_cs_cap_screw,vendors=[["Amazon","https://www.amazon.it/gp/product/B007UOXRY0/"],])

---

### variable FL_MAG_M3_CS_D10x5 {#variable-FL_MAG_M3_CS_D10x5}

__Default:__

    fl_Magnet(name="mag_M3_cs_d10x5",description="M3 countersink magnet d10x5mm 2.0kg",d=10,thick=5,cs=FL_CS_UNI_M3,csh=3,nop_screw=M3_cs_cap_screw,vendors=[["Amazon","https://www.amazon.it/gp/product/B001TOJESK/"],])

---

### variable FL_MAG_M4_CS_D10x5 {#variable-FL_MAG_M4_CS_D10x5}

__Default:__

    fl_Magnet(name="mag_M4_cs_d10x5",description="M4 countersink magnet d10x5mm",d=10,thick=5,cs=FL_CS_UNI_M4,csh=3,nop_screw=M4_cs_cap_screw,vendors=[["Amazon","https://www.amazon.it/gp/product/B09QQJNYVN"],])

---

### variable FL_MAG_M4_CS_D32x6 {#variable-FL_MAG_M4_CS_D32x6}

__Default:__

    fl_Magnet(name="mag_M4_cs_d32x6",description="M4 countersink magnet d32x6mm 29.0kg",d=32,thick=6,cs=FL_CS_UNI_M3,csh=2,nop_screw=M3_cs_cap_screw,vendors=[["Amazon","https://www.amazon.it/gp/product/B07RQL2ZSS/"],])

---

### variable FL_MAG_NS {#variable-FL_MAG_NS}

__Default:__

    "mag"

namespace for pin headers engine

---

### variable FL_MAG_RECT_10x5x1 {#variable-FL_MAG_RECT_10x5x1}

__Default:__

    fl_Magnet(name="mag_rect_10x5x1",description="rectangular magnet 10x5x1mm",size=[10,5,1],vendors=[["Amazon","https://www.amazon.it/gp/product/B06XQNG59T/"],])

---

### variable FL_MAG_RECT_10x5x2 {#variable-FL_MAG_RECT_10x5x2}

__Default:__

    fl_Magnet(name="mag_rect_10x5x2",description="rectangular magnet 10x5x2mm",size=[10,5,2],vendors=[["Amazon","https://www.amazon.it/gp/product/B075PBJ31D/"],])

## Functions {#Functions}

---

### function fl_Magnet {#function-fl_Magnet}

__Syntax:__

```text
fl_Magnet(name,description,d,thick,size,cs,csh,nop_screw,vendors)
```

constructor

---

### function fl_mag_cs {#function-fl_mag_cs}

__Syntax:__

```text
fl_mag_cs(type,value)
```

---

### function fl_mag_csH {#function-fl_mag_csH}

__Syntax:__

```text
fl_mag_csH(type,value)
```

---

### function fl_mag_d {#function-fl_mag_d}

__Syntax:__

```text
fl_mag_d(type,value)
```

## Modules {#Modules}

---

### module fl_magnet {#module-fl_magnet}

__Syntax:__

    fl_magnet(verbs=FL_ADD,type,nop_screw,direction,octant)

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                       |
| ------------- | --------- | ------------------------------------------------- |
| $fl_tolerance | Parameter | modify the object size during FL_FOOTPRINT        |
| $fl_thickness | Parameter | thickness for screws during FL_DRILL and FL_MOUNT |
| $FL_ADD       | Root      | FL_ADD attribute, applied to the countersink footprint and to the screw drill |
| $FL_FOOTPRINT | Root      | FL_FOOTPRINT attribute                            |
| $FL_MOUNT     | Root      | FL_MOUNT attribute                                |
| $mag_h        | Children  | FL_LAYOUT magnet height                           |
|               | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                 |

TODO: the screw used during FL_MOUNT is built with a shaft length equal to
the magnet height + $fl_thickness. A better solution would be to use an
externally provided screw passed as a child.


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_FOOTPRINT, plus FL_DRILL, FL_LAYOUT and FL_MOUNT for magnets with screw (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__type__  
magnet object

__nop_screw__  
nominal screw overloading from NopSCADlib specifications

__direction__  
desired direction [director,rotation], native direction when undef

__octant__  
when undef native positioning is used (+Z)


