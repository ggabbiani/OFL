# package artifacts/din_rails {#package-artifactsdin_rails}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[artifacts/din_rails] --o|include| A2[foundation/dimensions]
    A1 --o|include| A3[foundation/label]
    A1 --o|include| A4[foundation/unsafe_defs]
    A1 --o|include| A5[foundation/util]
    A1 --o|use| A6[foundation/3d-engine]
    A1 --o|use| A7[foundation/bbox-engine]
    A1 --o|use| A8[foundation/hole-engine]
    A1 --o|use| A9[foundation/mngm-engine]
    A1 --o|use| A10[foundation/type-engine]
```

A DIN rail is a metal rail of a standard type widely used for mounting
circuit breakers and industrial control equipment inside equipment racks.
These products are typically made from cold rolled carbon steel sheet with a
zinc-plated or chromed bright surface finish. Although metallic, they are
meant only for mechanical support and are not used as a busbar to conduct
electric current, though they may provide a chassis grounding connection.

The term derives from the original specifications published by Deutsches
Institut für Normung (DIN) in Germany, which have since been adopted as
European (EN) and international (IEC) standards. The original concept was
developed and implemented in Germany in 1928, and was elaborated into the
present standards in the 1950s.

![DIN rails](800x600/fig-din_rails.png)

## Organization

The package manages three type of objects:

- **punches**: ancillary type, eventually moved elsewhere in the future, defining
  the punch type to be performed on a rail.
- **profiles**: representing the different rail sections available. Currently
  supported types are type Ω top head sections.  DIN profile instances are
  all prefixed with **TS**. The list of available profiles is contained in
  [variable FL_DIN_TS_INV](#variable-FL_DIN_TS_INV).
- **DIN rails**: concrete rail instantiations. DIN rail instances are
  prefixed with **TH**. The list of available rails is provided in
  [variable FL_DIN_RAIL_INV](#variable-FL_DIN_RAIL_INV) .

## Legal

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_DIN_NS {#variable-FL_DIN_NS}

__Default:__

    "DIN"

prefix used for namespacing

---

### variable FL_DIN_PUNCH_4p2 {#variable-FL_DIN_PUNCH_4p2}

__Default:__

    concat(fl_Punch(20),[["DIN/rail/punch_d",4.2],["DIN/rail/punch_len",12.2],])

4.2 mm stepped punch

---

### variable FL_DIN_PUNCH_6p3 {#variable-FL_DIN_PUNCH_6p3}

__Default:__

    concat(fl_Punch(25),[["DIN/rail/punch_d",6.3],["DIN/rail/punch_len",18],])

6.3 mm stepped punch

---

### variable FL_DIN_RAIL_INV {#variable-FL_DIN_RAIL_INV}

__Default:__

    [FL_DIN_RAIL_TH15,FL_DIN_RAIL_TH35,FL_DIN_RAIL_TH35D]

DIN rail constructor inventory.

Every constructor - while instantiating different concrete rail - has the
same signature:

    Constructor(length,punched=true);


---

### variable FL_DIN_RAIL_TH15 {#variable-FL_DIN_RAIL_TH15}

__Default:__

    function(length,punched=true)fl_DIN_Rail(profile=FL_DIN_TS15,punch=punched?FL_DIN_PUNCH_4p2:undef,length=length)

Constructor for 15mm DIN rail with eventual 4.2mm punch

---

### variable FL_DIN_RAIL_TH35 {#variable-FL_DIN_RAIL_TH35}

__Default:__

    function(length,punched=true)fl_DIN_Rail(profile=FL_DIN_TS35,punch=punched?FL_DIN_PUNCH_6p3:undef,length=length)

Constructor for 35mm DIN rail with eventual 6.3mm punch

---

### variable FL_DIN_RAIL_TH35D {#variable-FL_DIN_RAIL_TH35D}

__Default:__

    function(length,punched=true)fl_DIN_Rail(profile=FL_DIN_TS35D,punch=punched?FL_DIN_PUNCH_6p3:undef,length=length)

Constructor for 35mm DIN 'depth' variant rail with eventual 6.3mm punch

---

### variable FL_DIN_TS15 {#variable-FL_DIN_TS15}

__Default:__

    fl_DIN_TopHatSection("TS15",size=[[10.5,15],5.5],r=[0.2,0.5])

Top hat section profile IEC/EN 60715 – 15×5.5 mm

![FL_DIN_TS15](800x600/fig-TS15_section.png)


---

### variable FL_DIN_TS35 {#variable-FL_DIN_TS35}

__Default:__

    fl_DIN_TopHatSection("TS35",size=[[27,35],7.5],r=[.8,.8])

Top hat section profile IEC/EN 60715 – 35×7.5 mm

![FL_DIN_TS35](800x600/fig-TS35_section.png)


---

### variable FL_DIN_TS35D {#variable-FL_DIN_TS35D}

__Default:__

    fl_DIN_TopHatSection("TS35D",size=[[27,35],15],r=[1.25,1.25],thick=1.5)

Top hat section profile IEC/EN 60715 – 35×15 mm

![FL_DIN_TS35D](800x600/fig-TS35D_section.png)


---

### variable FL_DIN_TS_INV {#variable-FL_DIN_TS_INV}

__Default:__

    fl_Inventory([FL_DIN_TS15,FL_DIN_TS35,FL_DIN_TS35D])

DIN profile inventory

## Functions {#Functions}

---

### function fl_DIN_Rail {#function-fl_DIN_Rail}

__Syntax:__

```text
fl_DIN_Rail(profile,length,punch)
```

DIN Rails constructor.

Supported verbs are FL_ADD, FL_BBOX, FL_CUTOUT and FL_FOOTPRINT (plus
FL_AXES). Punched rails support also FL_LAYOUT and FL_MOUNT: for each slot
fully contained in the rail length, a hole is defined in its center on the
internal side of the rail base (normal +Y, depth equal to the profile
thickness, see [fl_holes()](../foundation/core.md#function-fl_holes)).


__Parameters:__

__profile__  
one of the supported profiles (see [variable FL_DIN_TS_INV](#variable-FL_DIN_TS_INV))

__length__  
overall rail length

__punch__  
optional parameter as returned from [fl_Punch()](#function-fl_Punch)


---

### function fl_DIN_TopHatSection {#function-fl_DIN_TopHatSection}

__Syntax:__

```text
fl_DIN_TopHatSection(name,description,size,r,thick=1)
```

Constructor for Top hat section (TH), type O, or type Ω, with hat-shaped
cross section.


__Parameters:__

__description__  
optional description

__size__  
Rails size in [[width-min,width-max],height]

__r__  
internal radii [upper radius,lower radius]


---

### function fl_DIN_profilePoints {#function-fl_DIN_profilePoints}

__Syntax:__

```text
fl_DIN_profilePoints(type,value)
```

DIN profile points property

---

### function fl_DIN_profileSize {#function-fl_DIN_profileSize}

__Syntax:__

```text
fl_DIN_profileSize(type,value)
```

DIN profile size in [[width-min,width-max],height] format

---

### function fl_DIN_profileThick {#function-fl_DIN_profileThick}

__Syntax:__

```text
fl_DIN_profileThick(type,value)
```

DIN profile thickness property

---

### function fl_DIN_railProfile {#function-fl_DIN_railProfile}

__Syntax:__

```text
fl_DIN_railProfile(type,value)
```

DIN rail profile property

---

### function fl_Punch {#function-fl_Punch}

__Syntax:__

```text
fl_Punch(step)
```

Punch constructor: it actually defines only the punch step, while the
concrete punch shape is defined by the children passed to the punch engine.


## Modules {#Modules}

---

### module fl_DIN_puncher {#module-fl_DIN_puncher}

__Syntax:__

    fl_DIN_puncher()

This module defines the punch shape stepped by.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                               |
| ------------- | --------- | ----------------------------------------- |
| $punch_object | Parameter | punch object (see [fl_punch{}](#module-fl_punch))             |
| $punch_step   | Parameter | punch stepping (see [fl_punch{}](#module-fl_punch))           |
| $punch_thick  | Parameter | punch thickness (see [fl_punch{}](#module-fl_punch))          |


---

### module fl_DIN_rail {#module-fl_DIN_rail}

__Syntax:__

    fl_DIN_rail(verbs=FL_ADD,this,cut_drift=0,cut_dirs,octant,direction)

DIN rail engine module.

FL_LAYOUT and FL_MOUNT (punched rails only, see [fl_DIN_Rail()](#function-fl_DIN_Rail)) lay out
children on the rail holes: the rail doesn't know which screw is the right
one (countersunk, cap etc.), so during FL_MOUNT children are expected to be
the actual screws, oriented through $hole_direction.

Example:

    rail = FL_DIN_RAIL_TH35(100);
    fl_DIN_rail(FL_MOUNT,rail)
      fl_screw(type=fl_Screw(M6_cap_screw,longer_than=$hole_depth+5),direction=$hole_direction);

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name             | Context   | Description                                           |
| ---------------- | --------- | ----------------------------------------------------- |
| $fl_thickness    | Parameter | Used during FL_CUTOUT (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness))       |
| $fl_tolerance    | Parameter | Used during FL_CUTOUT and FL_FOOTPRINT (see [fl_canonicalTolerance()](../foundation/core.md#function-fl_canonicalTolerance)) |
| $FL_BBOX         | Root      | FL_BBOX attribute                                     |
| $FL_LAYOUT       | Root      | FL_LAYOUT attribute                                   |
| $FL_MOUNT        | Root      | FL_MOUNT attribute                                    |
|                  | Children  | see [fl_hole_Context{}](../foundation/hole-engine.md#module-fl_hole_Context) (FL_LAYOUT, FL_MOUNT)           |
|                  | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                     |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__cut_drift__  
translation applied to cutout (default 0)

__cut_dirs__  
Cutout direction list in floating semi-axis list (see also [fl_tt_isAxisList()](../foundation/traits-engine.md#function-fl_tt_isAxisList)).

Example:

    cut_dirs=[-Z,+Z]

in this case the rail will perform a cutout along -Z and +Z.

:memo: **NOTE:** when undefined this parameter defaults to the preferred cutout
directions as specified by [fl_preferredCutouts()](../foundation/core.md#function-fl_preferredCutouts).


__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])


---

### module fl_punch {#module-fl_punch}

__Syntax:__

    fl_punch(punch,length,thick)

Performs a punch along the Z axis using children.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                              |
| ------------- | --------- | -------------------------------------------------------- |
| $punch_object | Children  | the punch object containing stepping data                |
| $punch_step   | Children  | punch stepping                                           |
| $punch_thick  | Children  | thickness of the performed punch to be used by children  |

TODO: extend to other generic axes, move source into core library


__Parameters:__

__punch__  
as returned by [fl_Punch()](#function-fl_Punch)


