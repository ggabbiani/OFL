# package vitamins/spdts {#package-vitaminsspdts}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/spdts] --o|include| A2[foundation/core]
    A1 --o|use| A3[foundation/3d-engine]
    A1 --o|use| A4[foundation/bbox-engine]
    A1 --o|use| A5[foundation/mngm-engine]
    A1 --o|use| A6[foundation/type-engine]
```

Single pole, double throw switch.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_SODAL_SPDT {#variable-FL_SODAL_SPDT}

__Default:__

    let(len=40,d=19,head_d=22,head_h=+2)fl_Object(bbox=[[-head_d/2,-head_d/2,-len+head_h],[+head_d/2,+head_d/2,head_h],],name="B077HJT92M",description="SODIAL(R) SPDT Button Switch 220V",supported_verbs=[FL_ADD,FL_BBOX,FL_DRILL],others=[["nominal diameter",d],["length",len],["head diameter",head_d],["head height",head_h],fl_vendor(value=[["Amazon","https://www.amazon.it/gp/product/B077HJT92M/"],]),])

---

### variable FL_SPDT_INV {#variable-FL_SPDT_INV}

__Default:__

    fl_Inventory([FL_SODAL_SPDT])

## Functions {#Functions}

---

### function fl_spdt_d {#function-fl_spdt_d}

__Syntax:__

```text
fl_spdt_d(type)
```

---

### function fl_spdt_headD {#function-fl_spdt_headD}

__Syntax:__

```text
fl_spdt_headD(type)
```

---

### function fl_spdt_headH {#function-fl_spdt_headH}

__Syntax:__

```text
fl_spdt_headH(type)
```

---

### function fl_spdt_l {#function-fl_spdt_l}

__Syntax:__

```text
fl_spdt_l(type)
```

## Modules {#Modules}

---

### module fl_spdt {#module-fl_spdt}

__Syntax:__

    fl_spdt(verbs=FL_ADD,type,direction,octant)

__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__type__  
prototype

__direction__  
desired direction [director,rotation], native direction when undef ([+Z,0])

__octant__  
when undef native positioning is used


