# package vitamins/knurl_nuts {#package-vitaminsknurl_nuts}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/knurl_nuts] --o|include| A2[foundation/core]
    A1 --o|include| A3[vitamins/screw]
    A1 --o|use| A4[foundation/3d-engine]
    A1 --o|use| A5[foundation/mngm-engine]
    A1 --o|use| A6[import]
```

Knurl nuts (aka 'inserts') definition module.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_KNUT_FIRST {#variable-FL_KNUT_FIRST}

__Default:__

    function(nuts)assert(len(nuts))nuts[0]

in a list of knurl nuts find out the __first__ one

---

### variable FL_KNUT_LINEAR_M2p5x10 {#variable-FL_KNUT_LINEAR_M2p5x10}

__Default:__

    fl_knut_Linear(2.5,10,3.5,0.4,[1.9,2.0,1.9])

Linear thread knurled nut M2x10mm

---

### variable FL_KNUT_LINEAR_M2p5x4 {#variable-FL_KNUT_LINEAR_M2p5x4}

__Default:__

    fl_knut_Linear(2.5,4,3.5,0.4,[1.15,1.15])

Linear thread knurled nut M2.5x3.5mm

---

### variable FL_KNUT_LINEAR_M2p5x6 {#variable-FL_KNUT_LINEAR_M2p5x6}

__Default:__

    fl_knut_Linear(2.5,6,3.5,0.4,[1.5,1.5])

Linear thread knurled nut M2x6mm

---

### variable FL_KNUT_LINEAR_M2p5x8 {#variable-FL_KNUT_LINEAR_M2p5x8}

__Default:__

    fl_knut_Linear(2.5,8,3.5,0.4,[1.3,1.4,1.3])

Linear thread knurled nut M2x8mm

---

### variable FL_KNUT_LINEAR_M2x10 {#variable-FL_KNUT_LINEAR_M2x10}

__Default:__

    fl_knut_Linear(2,10,3.5,0.5,[1.9,2.0,1.9])

Linear thread knurled nut M2x10mm

---

### variable FL_KNUT_LINEAR_M2x4 {#variable-FL_KNUT_LINEAR_M2x4}

__Default:__

    fl_knut_Linear(2,4,3.5,0.6,[1.15,1.15])

Linear thread knurled nut M2x4mm

---

### variable FL_KNUT_LINEAR_M2x6 {#variable-FL_KNUT_LINEAR_M2x6}

__Default:__

    fl_knut_Linear(2,6,3.5,0.6,[1.5,1.5])

Linear thread knurled nut M2x6mm

---

### variable FL_KNUT_LINEAR_M2x8 {#variable-FL_KNUT_LINEAR_M2x8}

__Default:__

    fl_knut_Linear(2,8,3.5,0.5,[1.3,1.4,1.3])

Linear thread knurled nut M2x8mm

---

### variable FL_KNUT_LINEAR_M3x10 {#variable-FL_KNUT_LINEAR_M3x10}

__Default:__

    fl_knut_Linear(3,10,5,0.5,[1.6,1.5,1.6])

Linear thread knurled nut M3x10mm

---

### variable FL_KNUT_LINEAR_M3x4 {#variable-FL_KNUT_LINEAR_M3x4}

__Default:__

    fl_knut_Linear(3,4,5,0.5,[1.2,1.2])

Linear thread knurled nut M3x4mm

---

### variable FL_KNUT_LINEAR_M3x6 {#variable-FL_KNUT_LINEAR_M3x6}

__Default:__

    fl_knut_Linear(3,6,5,0.5,[1.5,1.5])

Linear thread knurled nut M3x6mm

---

### variable FL_KNUT_LINEAR_M3x8 {#variable-FL_KNUT_LINEAR_M3x8}

__Default:__

    fl_knut_Linear(3,8,5,0.5,[1.9,1.9])

Linear thread knurled nut M3x8mm

---

### variable FL_KNUT_LINEAR_M4x10 {#variable-FL_KNUT_LINEAR_M4x10}

__Default:__

    fl_knut_Linear(4,10,6,0.5,[1.9,1.7,1.9])

Linear thread knurled nut M4x10mm

---

### variable FL_KNUT_LINEAR_M4x4 {#variable-FL_KNUT_LINEAR_M4x4}

__Default:__

    fl_knut_Linear(4,4,6,0.5,[1.3,1.3])

Linear thread knurled nut M4x4mm

---

### variable FL_KNUT_LINEAR_M4x6 {#variable-FL_KNUT_LINEAR_M4x6}

__Default:__

    fl_knut_Linear(4,6,6,0.5,[1.7,1.7])

Linear thread knurled nut M4x6mm

---

### variable FL_KNUT_LINEAR_M4x8 {#variable-FL_KNUT_LINEAR_M4x8}

__Default:__

    fl_knut_Linear(4,8,6,0.5,[2.3,2.3])

Linear thread knurled nut M4x8mm

---

### variable FL_KNUT_LINEAR_M5x10 {#variable-FL_KNUT_LINEAR_M5x10}

__Default:__

    fl_knut_Linear(5,10,7.0,0.8,[1.7,1.5,1.7])

Linear thread knurled nut M5x10mm

---

### variable FL_KNUT_LINEAR_M5x6 {#variable-FL_KNUT_LINEAR_M5x6}

__Default:__

    fl_knut_Linear(5,6,7.0,0.5,[1.9,1.9])

Linear thread knurled nut M5x6mm

---

### variable FL_KNUT_LINEAR_M5x8 {#variable-FL_KNUT_LINEAR_M5x8}

__Default:__

    fl_knut_Linear(5,8,7.0,0.5,[2.4,2.4])

Linear thread knurled nut M5x8mm

---

### variable FL_KNUT_LONGEST {#variable-FL_KNUT_LONGEST}

__Default:__

    function(nuts)fl_list_max(nuts,function(item)fl_thick(item))

in a list of knurl nuts find out the __longest__ one

---

### variable FL_KNUT_NOMINAL_DRILL {#variable-FL_KNUT_NOMINAL_DRILL}

__Default:__

    [[2,[3.2,5.0,1.3]],[2.5,[4.0,6.7,1.6]],[3,[4.0,6.7,1.6]],[4,[5.6,9.1,2.1]],[5,[6.4,10.5,2.6]],[6,[8.0,13.7,3.3]],[8,[9.6,13.7,4.5]]]

table with nominal size and the corresponding suggested drill hole diameter,
length and wall (taken from https://www.ruthex.de/cdn/shop/files/Tabelle_DE_600x.jpg)

| Metric ISO Thread | Inch UNC thread | hole ⌀ | min. hole length | min. hole wall |
| ----------------- | --------------- | ------ | ---------------- | -------------- |
| M2                | #2-56           | 3.2    |  5.0             | 1.3            |
| M2,5              |                 | 4.0    |  6.7             | 1.6            |
| M3                | #4-40           | 4.0    |  6.7             | 1.6            |
| M4                | #8-32           | 5.6    |  9.1             | 2.1            |
| M5                | #10-24          | 6.4    | 10.5             | 2.6            |
| M6                | ¼"-20           | 8.0    | 13.7             | 3.3            |
| M8                |                 | 9.6    | 13.7             | 4.5            |

TODO: replace this variable with a function


---

### variable FL_KNUT_NS {#variable-FL_KNUT_NS}

__Default:__

    "knut"

namespace

---

### variable FL_KNUT_SHORTEST {#variable-FL_KNUT_SHORTEST}

__Default:__

    function(nuts)fl_list_min(nuts,function(item)fl_thick(item))

in a list of knurl nuts find out the __shortest__ one

---

### variable FL_KNUT_SPIRAL_M2p5x5p7 {#variable-FL_KNUT_SPIRAL_M2p5x5p7}

__Default:__

    fl_knut_Spiral(2.5,5.7,4.6,"vitamins/ruthex/m2p5x5p7.stl")

Double spiral thread knurled nut M2.5x5.7mm

---

### variable FL_KNUT_SPIRAL_M2x4p0 {#variable-FL_KNUT_SPIRAL_M2x4p0}

__Default:__

    fl_knut_Spiral(2,4.0,3.6,"vitamins/ruthex/m2x4p0.stl")

Double spiral thread knurled nut M2x4mm

---

### variable FL_KNUT_SPIRAL_M3x4p0 {#variable-FL_KNUT_SPIRAL_M3x4p0}

__Default:__

    fl_knut_Spiral(3,4.0,4.6,"vitamins/ruthex/m3x4p0.stl")

Double spiral thread knurled nut M3x4mm

---

### variable FL_KNUT_SPIRAL_M3x5p7 {#variable-FL_KNUT_SPIRAL_M3x5p7}

__Default:__

    fl_knut_Spiral(3,5.7,4.6,"vitamins/ruthex/m3x5p7.stl")

Double spiral thread knurled nut M3x5.7mm

---

### variable FL_KNUT_SPIRAL_M4x4p0 {#variable-FL_KNUT_SPIRAL_M4x4p0}

__Default:__

    fl_knut_Spiral(4,4.0,6.3,"vitamins/ruthex/m4x4p0.stl")

Double spiral thread knurled nut M4x4mm

---

### variable FL_KNUT_SPIRAL_M4x8p1 {#variable-FL_KNUT_SPIRAL_M4x8p1}

__Default:__

    fl_knut_Spiral(4,8.1,6.3,"vitamins/ruthex/m4x8p1.stl")

Double spiral thread knurled nut M4x8.1mm

---

### variable FL_KNUT_SPIRAL_M5x5p8 {#variable-FL_KNUT_SPIRAL_M5x5p8}

__Default:__

    fl_knut_Spiral(5,5.8,7.1,"vitamins/ruthex/m5x5p8.stl")

Double spiral thread knurled nut M5x5.8mm

---

### variable FL_KNUT_SPIRAL_M5x9p5 {#variable-FL_KNUT_SPIRAL_M5x9p5}

__Default:__

    fl_knut_Spiral(5,9.5,7.1,"vitamins/ruthex/m5x9p5.stl")

Double spiral thread knurled nut M5x9.5mm

---

### variable FL_KNUT_SPIRAL_M6x12p7 {#variable-FL_KNUT_SPIRAL_M6x12p7}

__Default:__

    fl_knut_Spiral(6,12.7,8.7,"vitamins/ruthex/m6x12p7.stl")

Double spiral thread knurled nut M6x12.7mm

---

### variable FL_KNUT_SPIRAL_M8x12p7 {#variable-FL_KNUT_SPIRAL_M8x12p7}

__Default:__

    fl_knut_Spiral(8,12.7,10.1,"vitamins/ruthex/m8x12p7.stl")

Double spiral thread knurled nut M8x12.7mm

## Functions {#Functions}

---

### function fl_knut_Linear {#function-fl_knut_Linear}

__Syntax:__

```text
fl_knut_Linear(nominal,length,diameter,tooth,rings)
```

Constructor for Linear knurl nuts.

The diameter used during FL_DRILL is equal to:

    «external diameter» - 2 * «tooth» + 0.1mm


__Parameters:__

__nominal__  
internal thread ⌀

__length__  
insert length

__diameter__  
external diameter

__tooth__  
tooth height

__rings__  
ring specification as a list of ring lengths


---

### function fl_knut_Spiral {#function-fl_knut_Spiral}

__Syntax:__

```text
fl_knut_Spiral(nominal,length,diameter,stl_file)
```

Constructor for double spiral knurl nuts.

The diameter used during FL_DRILL is taken from variable
FL_KNUT_NOMINAL_DRILL


__Parameters:__

__nominal__  
internal thread ⌀

__length__  
insert length

__diameter__  
external diameter

__stl_file__  
stl geometry file from Ruthex


---

### function fl_knut_drillD {#function-fl_knut_drillD}

__Syntax:__

```text
fl_knut_drillD(type,value)
```

diameter for FL_DRILL

---

### function fl_knut_inv {#function-fl_knut_inv}

__Syntax:__

```text
fl_knut_inv()
```

full knurl nuts inventory


---

### function fl_knut_linearInv {#function-fl_knut_linearInv}

__Syntax:__

```text
fl_knut_linearInv()
```

---

### function fl_knut_r {#function-fl_knut_r}

__Syntax:__

```text
fl_knut_r(type,value)
```

external radius, the internal radius being: [fl_knut_r()](#function-fl_knut_r)-[fl_knut_tooth()](#function-fl_knut_tooth)

---

### function fl_knut_rings {#function-fl_knut_rings}

__Syntax:__

```text
fl_knut_rings(type,value)
```

rings array in the format '[[height1,position1],[height2,position2,..]]`

---

### function fl_knut_screws {#function-fl_knut_screws}

__Syntax:__

```text
fl_knut_screws(knut,nops)
```

filter the passed inventory with «knut» feasible screws (i.e. with the same
nominal ⌀)


__Parameters:__

__knut__  
knurl nut to search for a screw

__nops__  
inventory of NopSCADlib screws


---

### function fl_knut_select {#function-fl_knut_select}

__Syntax:__

```text
fl_knut_select(inventory=fl_knut_inv(),nominal,thread,length,best)
```

Returns a list of knurl nuts fitting requirements (empty list if none was
found) or a sigle best matching knurl nut when the `best` function literal
is provided.


__Parameters:__

__nominal__  
nominal ⌀ in mm in form `[operator,value]` (see fl_list_Filter())

__thread__  
selector by thread type ("linear" or "spiral") in form `[operator,value]` (see fl_list_Filter())

__length__  
length selection in form `[operator,value]` (see fl_list_Filter())

__best__  
Function literal restricting the selection to the **unique** best matching knurl
nut or to «undef» in the selection result is empty.
If «undef» no restriction to the matching list is applied.



---

### function fl_knut_spiralInv {#function-fl_knut_spiralInv}

__Syntax:__

```text
fl_knut_spiralInv()
```

---

### function fl_knut_teeth {#function-fl_knut_teeth}

__Syntax:__

```text
fl_knut_teeth(type,value)
```

teeth number

---

### function fl_knut_thread {#function-fl_knut_thread}

__Syntax:__

```text
fl_knut_thread(type,value)
```

thread type used ("linear" or "spiral")

---

### function fl_knut_tooth {#function-fl_knut_tooth}

__Syntax:__

```text
fl_knut_tooth(type,value)
```

tooth height

## Modules {#Modules}

---

### module fl_knut {#module-fl_knut}

__Syntax:__

    fl_knut(verbs=FL_ADD,type,direction,octant)

knurl nuts engine

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name            | Context   | Description                                                   |
| --------------- | --------- | ------------------------------------------------------------- |
| $fl_thickness   | Parameter | ±Z thickness for FL_DRILL, FL_ASSEMBLY and FL_LAYOUT (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness)) |
| $knut_director  | Children  | FL_ASSEMBLY/FL_LAYOUT layout direction                        |
| $knut_thick     | Children  | FL_ASSEMBLY/FL_LAYOUT thickness along $knut_director          |
| $knut_thickness | Children  | FL_ASSEMBLY/FL_LAYOUT overall thickness (insert length + ±Z thickness) |
| $knut_length    | Children  | FL_ASSEMBLY/FL_LAYOUT insert length                           |
| $knut_nominal   | Children  | FL_ASSEMBLY/FL_LAYOUT nominal ⌀                               |
| $knut_obj       | Children  | FL_ASSEMBLY/FL_LAYOUT OFL insert object                       |
| $knut_verb      | Children  | verb currently triggering children (FL_ASSEMBLY or FL_LAYOUT) |
|                 | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                             |

:memo: **NOTE:** FL_ASSEMBLY expects a child screw to be passed


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

- `FL_ASSEMBLY`: The implementation of the `FL_ASSEMBLY` verb involves
  using screws as child modules, which is typically done when executing the
  `FL_MOUNT` verb elsewhere in OFL. In this case, however, a different choice
  was made since in reality the inserts are fixed by casting the support
  frame and therefore the screws are considered as accessory components
  (which excludes, among other things, the implementation of the verb
  `FL_MOUNT`). During assembly, the +Z thickness (see $fl_thickness) is
  used to translate the screws along Z+ semi-axis.
  The context variable $knut_thickness can be used for the screw length.
- `FL_DRILL`: carves the insert housing, entering from the +Z face and
  exactly as deep as the insert, plus a hole with the nominal ⌀ through the
  ±Z thickness (see $fl_thickness). The thickness on a semi-axis is the
  material to be completely crossed: when the -Z one is 0 the housing is
  blind.


__direction__  
desired direction [director,rotation], native direction when undef ([+Z])

__octant__  
when undef native positioning is used


