# package foundation/hole-engine {#package-foundationhole-engine}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[foundation/hole-engine] --o|include| A2[foundation/label]
    A1 --o|include| A3[vitamins/screw]
```

Hole engine implementation.

TODO: rename as 'hole-engine'

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Functions {#Functions}

---

### function fl_Hole {#function-fl_Hole}

__Syntax:__

```text
fl_Hole(position,d,normal=+Z,depth=0,ldir,loct,nop_screw)
```

hole constructor in key-value list format

__Parameters:__

__position__  
3d hole position

__d__  
hole diameter

__normal__  
normal vector __exiting__ the hole origin

__depth__  
when depth is null hole is pass-through

__ldir__  
OPTIONAL label direction in [direction,rotation] format

__loct__  
OPTIONAL label octant

__nop_screw__  
OPTIONAL full screw specifications as returned from [fl_screw_specs()](../vitamins/screw.md#function-fl_screw_specs) property.

:memo: **NOTE:** this is a NopSCADlib object.

TODO: rename as screw_specs



---

### function fl_hole_d {#function-fl_hole_d}

__Syntax:__

```text
fl_hole_d(hole,value)
```

---

### function fl_hole_depth {#function-fl_hole_depth}

__Syntax:__

```text
fl_hole_depth(hole,value)
```

---

### function fl_hole_ldir {#function-fl_hole_ldir}

__Syntax:__

```text
fl_hole_ldir(hole,value)
```

---

### function fl_hole_loct {#function-fl_hole_loct}

__Syntax:__

```text
fl_hole_loct(hole,value)
```

---

### function fl_hole_n {#function-fl_hole_n}

__Syntax:__

```text
fl_hole_n(hole,value)
```

---

### function fl_hole_pos {#function-fl_hole_pos}

__Syntax:__

```text
fl_hole_pos(hole,value)
```

---

### function fl_lay_holes {#function-fl_lay_holes}

__Syntax:__

```text
fl_lay_holes(holes)
```

return a matrix list with each item containing the corresponding hole
position translation. Functionally equivalent to translation used during
[fl_lay_holes{}](#module-fl_lay_holes).

TODO: remove if unused


---

### function fl_tt_isHole {#function-fl_tt_isHole}

__Syntax:__

```text
fl_tt_isHole(hole)
```

Hole representation as mandatory properties check:
- pos  : 3d hole position
- n    : applied surface normal
- d    : hole diameter
- depth: hole depth (0 means pass-thru hole)


---

### function fl_tt_isHoleList {#function-fl_tt_isHoleList}

__Syntax:__

```text
fl_tt_isHoleList(list)
```

Checks weather each «list» element is a hole

## Modules {#Modules}

---

### module fl_hole_Context {#module-fl_hole_Context}

__Syntax:__

    fl_hole_Context(hole,thick,ordinal,screw)

prepare context for children() holes

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name            | Context  | Description                                 |
| --------------- | -------- | ------------------------------------------- |
| $hole_pos       | Children | hole position                               |
| $hole_d         | Children | hole diameter                               |
| $hole_depth     | Children | hole depth (set to «thick» for pass-thru)   |
| $hole_direction | Children | [$hole_n,0]                                 |
| $hole_i         | Children | OPTIONAL hole number                        |
| $hole_label     | Children | OPTIONAL string label                       |
| $hole_ldir      | Children | [direction,rotation]                        |
| $hole_loct      | Children | label octant                                |
| $hole_n         | Children | hole normal                                 |
| $hole_screw     | Children | OPTIONAL hole screw                         |


__Parameters:__

__hole__  
hole instance as returned from [fl_Hole()](#function-fl_Hole)

__thick__  
fallback thickness

__ordinal__  
OPTIONAL hole number

__screw__  
fallback screw


---

### module fl_hole_debug {#module-fl_hole_debug}

__Syntax:__

    fl_hole_debug(holes,enable=[-X,+X,-Y,+Y,-Z,+Z],thick=0,screw)

Layouts of hole symbols

:memo: **NOTE:** supported normals are x,y or z semi-axis ONLY


__Parameters:__

__holes__  
list of holes specs

__enable__  
enabled normals in floating semi-axis list form

__thick__  
pass-through thickness

__screw__  
fallback screw


---

### module fl_holes {#module-fl_holes}

__Syntax:__

    fl_holes(holes,enable=[-X,+X,-Y,+Y,-Z,+Z],thick=0,screw,tolerance=0)

Layouts holes according to their defined positions, depth and enabled normals.

The «tolerance» enlarges the hole diameter and, by half of it on each end,
its length: a blind hole gets the clearance also on its bottom.

In order to avoid coplanar faces (see [Coplanar faces and
$FL_EPSILON](../../foundation/epsilon.md)), each hole also exceeds its entry
face by $FL_EPSILON. Holes without an explicit depth are pass-through (their
depth being «thick»), so they exceed by $FL_EPSILON also the exit face.

:memo: **NOTE:** supported normals are x,y or z semi-axis ONLY


__Parameters:__

__holes__  
list of holes specs

__enable__  
enabled normals in floating semi-axis list form

__thick__  
pass-through thickness

__screw__  
fallback screw

__tolerance__  
tolerance added to the hole ⌀ and length


---

### module fl_lay_holes {#module-fl_lay_holes}

__Syntax:__

    fl_lay_holes(holes,enable=[-X,+X,-Y,+Y,-Z,+Z],thick=0,screw)

Layouts children along a list of holes.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name | Context  | Description           |
| ---- | -------- | --------------------- |
|      | Children | see [fl_hole_Context{}](#module-fl_hole_Context) |

:memo: **NOTE:** supported normals are x,y or z semi-axis ONLY



__Parameters:__

__holes__  
list of hole specs

__enable__  
enabled normals in floating semi-axis list form

__thick__  
pass-through thickness

TODO: replace with $fl_thickness?


__screw__  
fallback screw

TODO: really needed?



