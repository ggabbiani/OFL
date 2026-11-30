# package foundation/mngm-engine {#package-foundationmngm-engine}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[foundation/mngm-engine] --o|include| A2[foundation/unsafe_defs]
    A1 --o|use| A3[foundation/bbox-engine]
```

Verb management for OpenSCAD Foundation Library.

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Functions {#Functions}

---

### function fl_ignoreUnsupportedVerbs {#function-fl_ignoreUnsupportedVerbs}

__Syntax:__

```text
fl_ignoreUnsupportedVerbs()
```

Returns the value of $fl_ignore_unsupported_verbs (false when undef).

When true, the next [fl_vmanage{}](3d-engine.md#module-fl_vmanage)/[fl_2d_vmanage{}](2d-engine.md#module-fl_2d_vmanage) invocation filters out the
verbs not supported by its object instead of raising an error. The variable
is reset to false in the children context of [fl_vmanage{}](3d-engine.md#module-fl_vmanage)/[fl_2d_vmanage{}](2d-engine.md#module-fl_2d_vmanage),
so that it affects only the object directly invoked by the parent and not
its sub-components.

Example: a parent propagating its verbs to a component during FL_ASSEMBLY

    let($fl_ignore_unsupported_verbs=true)
      fl_hd([FL_ADD,FL_ASSEMBLY],FL_HD_EVO860); // FL_ASSEMBLY is ignored

Runtime contexts:

| Name                         | Context   | Description                       |
| ---------------------------- | --------- | --------------------------------- |
| $fl_ignore_unsupported_verbs | Parameter | (bool) unsupported verbs filtered out instead of rejected |


---

### function fl_verbsCheck {#function-fl_verbsCheck}

__Syntax:__

```text
fl_verbsCheck(verbs,this,caller)
```

Checks «verbs» against the verbs supported by «this» (see
[fl_supportedVerbs()](core.md#function-fl_supportedVerbs)), returning «verbs» unchanged. FL_AXES is always
accepted, being implemented by the library itself. An object declaring no
supported verbs is an error.

When the context variable $fl_ignore_unsupported_verbs is true, unsupported
verbs are silently filtered out instead of raising an error. This is meant
for parents propagating their verbs to components (ex. FL_ASSEMBLY passed
to a component not implementing it).

«caller» is the name of the OFL module used in the error message.

Runtime contexts:

| Name                         | Context   | Description                       |
| ---------------------------- | --------- | --------------------------------- |
| $fl_ignore_unsupported_verbs | Parameter | see [fl_ignoreUnsupportedVerbs()](#function-fl_ignoreUnsupportedVerbs)   |


## Modules {#Modules}

---

### module fl_generic_vloop {#module-fl_generic_vloop}

__Syntax:__

    fl_generic_vloop(verbs,bbox,M=I,D=I)

This module is the generic (i.e. valid for both two-dimensional and
three-dimensional spaces) low-level API implementing the main verb-driven
loop of each OFL API.

Formally this is divided in three steps:

1. verb looping
2. quadrant/octant translation (matrix «M»)
3. orientation along a given direction / angle (matrix «D»)

**1. Verb looping:**

Each verb passed in the verb list parameter triggers the children modules
with an execution context describing:

- the verb actually triggered (so the primitive to be implemented by children
  modules)
- the OpenSCAD character modifier (see [OpenSCAD User Manual/Modifier
  Characters](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Modifier_Characters))

Passing a verb list like `[FL_ADD, FL_DRILL]` will loop children modules two
times, once for the FL_ADD implementation and once for the FL_DRILL.

The only exception to this is the FL_AXES verb, that needs to be executed
outside the children transformation pipeline (without applying matrix «M»).
FL_AXES implementation must be provided as child sub module with index equal
to 1.

So a verb list like `[FL_ADD, FL_AXES, FL_DRILL]` will trigger the
0-indexed child module twice: once for FL_ADD and once for FL_DRILL.

FL_AXES will be executed separately by this API triggering the 1-indexed
child module if the following conditions are met:

- FL_AXES is present in the verb list parameter
- the number of children sub module is >1.

**2. Quadrant/octant translation**

A coordinate system divides space in different zones,
four [quadrants](https://en.wikipedia.org/wiki/Quadrant_(plane_geometry)) for
two-dimensional spaces, eight
[octants](https://en.wikipedia.org/wiki/Octant_(solid_geometry)) for
three-dimensional ones.

Using the bounding-box information provided by the «bbox» parameter, we can
place the shapes defined by children modules exactly in one of these zones
passing to this primitive the corresponding translation matrix «M».

**3. Orientation**

OFL can also orient shapes defined by child modules along any axis in space
and additionally rotate around it. This operation - available only for
three-dimensional spaces - is performed through the matrix «D».

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                       |
| -------------- | --------- | ------------------------------------------------- |
| $FL_<verb>     | Root      | verb attribute providing $this_modifier (see [fl_verb2modifier()](core.md#function-fl_verb2modifier)) |
| $dbg_Assert    | Debug     | parameter checks enabled (see [fl_dbg_assert()](core.md#function-fl_dbg_assert))    |
| $this_verb     | Children  | current parsed verb                               |
| $this_modifier | Children  | current verb modifier (one of "OFF", "ON", "DEBUG", "ONLY" or "TRANSPARENT") |


__Parameters:__

__verbs__  
verb list

__bbox__  
mandatory bounding box

__M__  
translation matrix used for positioning

__D__  
transformation matrix used for orientation


---

### module fl_generic_vmanage {#module-fl_generic_vmanage}

__Syntax:__

    fl_generic_vmanage(verbs,this,positioning,direction,m=function(positioning,type)I,d=function(direction)I)

This module is a high-level generic (i.e. valid for both two-dimensional and
three-dimensional spaces) version of [fl_generic_vloop{}](#module-fl_generic_vloop), it does pretty much
the same things but with an improved interface and an enriched children
context.

«this» must declare its supported verbs (see [fl_supportedVerbs()](core.md#function-fl_supportedVerbs)): any
unsupported verb is rejected before generating geometry (or filtered out
when [fl_ignoreUnsupportedVerbs()](#function-fl_ignoreUnsupportedVerbs) is true, see [fl_verbsCheck()](#function-fl_verbsCheck)).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name                         | Context   | Description                                         |
| ---------------------------- | --------- | --------------------------------------------------- |
| $fl_clearance                | Parameter | clearance normalized for children ([fl_canonicalClearance()](core.md#function-fl_canonicalClearance)) |
| $fl_thickness                | Parameter | thickness normalized for children ([fl_canonicalThickness()](core.md#function-fl_canonicalThickness)) |
| $fl_tolerance                | Parameter | tolerance normalized for children ([fl_canonicalTolerance()](core.md#function-fl_canonicalTolerance)) |
| $fl_ignore_unsupported_verbs | Parameter | see [fl_ignoreUnsupportedVerbs()](#function-fl_ignoreUnsupportedVerbs)                     |
| $this                        | Children  | managed object                                      |
| $this_verb                   | Children  | currently processed verb                            |
| $this_size                   | Children  | object dimensions                                   |
| $this_bbox                   | Children  | bounding box corners in [low,high] format           |
| $this_direction              | Children  | orientation in [director,rotation] format           |
| $fl_clearance                | Children  | clearance value for $this_verb                      |
| $fl_thickness                | Children  | thickness for $this_verb, in [[-X,+X],[-Y,+Y],[-Z,+Z]] form |
| $fl_tolerance                | Children  | tolerance value for $this_verb                      |
| $fl_ignore_unsupported_verbs | Children  | reset to false: affects only «this», not its sub-components |
|                              | Children  | see [fl_generic_vloop{}](#module-fl_generic_vloop)                              |


__Parameters:__

__positioning__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef

__m__  
function literal providing the positioning matrix M

__d__  
function literal providing the orientation matrix D


