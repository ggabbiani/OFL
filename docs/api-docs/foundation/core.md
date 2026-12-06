# package foundation/core {#package-foundationcore}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[foundation/core] --o|use| A2[foundation/traits-engine]
```

Base definitions for OpenSCAD.

Each module and function documents its runtime contexts providing a similar
table (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name    | Context   | Description                              |
| ------- | --------- | ---------------------------------------- |
| $FL_ADD | Root      | «$FL_ADD» description following here ... |
| $fl_xxx | Parameter | «$fl_xxx» description following here ... |
| $ns_yyy | Children  | «$ns_yyy» description following here ... |

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable $FL_ADD {#variable-dollar-FL_ADD}

__Default:__

    is_undef($FL_ADD)?"ON":$FL_ADD

---

### variable $FL_ASSEMBLY {#variable-dollar-FL_ASSEMBLY}

__Default:__

    is_undef($FL_ASSEMBLY)?"ON":$FL_ASSEMBLY

---

### variable $FL_AXES {#variable-dollar-FL_AXES}

__Default:__

    is_undef($FL_AXES)?"ON":$FL_AXES

---

### variable $FL_BBOX {#variable-dollar-FL_BBOX}

__Default:__

    is_undef($FL_BBOX)?"TRANSPARENT":$FL_BBOX

---

### variable $FL_CUTOUT {#variable-dollar-FL_CUTOUT}

__Default:__

    is_undef($FL_CUTOUT)?"ON":$FL_CUTOUT

---

### variable $FL_DRILL {#variable-dollar-FL_DRILL}

__Default:__

    is_undef($FL_DRILL)?"ON":$FL_DRILL

---

### variable $FL_EPSILON {#variable-dollar-FL_EPSILON}

__Default:__

    is_undef($FL_EPSILON)?0.01:$FL_EPSILON

Overlap introduced where two shapes would otherwise share coplanar faces
(ex. a hole subtracted from a solid of the same thickness), valid both in
preview and render.

Boolean operations on exactly coplanar faces are mathematically well
defined, but floating point calculations can make them only nearly
coplanar, so that the result depends on the geometry engine (ex. Manifold
leaving a zero thickness membrane in place of a pass-through hole). The
same overlap removes the z-fighting during preview.

The overlap must never alter the object geometry: subtracted shapes exceed
the solid only outside of it, added shapes compenetrate only inside. See
[Coplanar faces and $FL_EPSILON](../../foundation/epsilon.md) for the
complete rules and patterns.

Root context global setting: 0.01 when undefined.


---

### variable $FL_FOOTPRINT {#variable-dollar-FL_FOOTPRINT}

__Default:__

    is_undef($FL_FOOTPRINT)?"ON":$FL_FOOTPRINT

---

### variable $FL_HOLDERS {#variable-dollar-FL_HOLDERS}

__Default:__

    is_undef($FL_HOLDERS)?"ON":$FL_HOLDERS

---

### variable $FL_LAYOUT {#variable-dollar-FL_LAYOUT}

__Default:__

    is_undef($FL_LAYOUT)?"ON":$FL_LAYOUT

---

### variable $FL_MOUNT {#variable-dollar-FL_MOUNT}

__Default:__

    is_undef($FL_MOUNT)?"ON":$FL_MOUNT

---

### variable $FL_PAYLOAD {#variable-dollar-FL_PAYLOAD}

__Default:__

    is_undef($FL_PAYLOAD)?"DEBUG":$FL_PAYLOAD

---

### variable FL_2D {#variable-FL_2D}

__Default:__

    function(p)fl_2(p)

function literal converting 3D to 2D coords by clipping Z plane

NOTE: it's safe to be used as function literal parameter in [fl_list_transform()](#function-fl_list_transform)


---

### variable FL_3D {#variable-FL_3D}

__Default:__

    function(p)[p.x,p.y,0]

function literal converting from 2d to 3d by projection on plane Z==0

NOTE: it's safe to be used as function literal parameter in [fl_list_transform()](#function-fl_list_transform)


---

### variable FL_ADD {#variable-FL_ADD}

__Default:__

    "FL_ADD add base shape (no components nor screws)"

add a base shape (with no components nor screws)

---

### variable FL_ASSEMBLY {#variable-FL_ASSEMBLY}

__Default:__

    "FL_ASSEMBLY add predefined component shape(s)"

add predefined component shape(s).

:memo: **NOTE:** this operation doesn't include screws, for these see [variable FL_MOUNT](#variable-FL_MOUNT)


---

### variable FL_AXES {#variable-FL_AXES}

__Default:__

    "FL_AXES draw of local reference axes"

draws local reference axes

---

### variable FL_BBOX {#variable-FL_BBOX}

__Default:__

    "FL_BBOX adds a bounding box containing the object"

adds a bounding box containing the object

---

### variable FL_CUTOUT {#variable-FL_CUTOUT}

__Default:__

    "FL_CUTOUT"

Layout of predefined cutout shapes (±X,±Y,±Z).

Cutouts are provided through extrusion of object sections along one or more
semi-axes (±X,±Y,±Z).

**Supported directions**

The supported cutout directions are specified via [fl_preferredCutouts()](#function-fl_preferredCutouts) property as a
list of directions along which the cutout occurs. Audio jacks for example
support cutout along +X axis, while DIN rails support cutout on -Z and +Z axes.

When triggering the FL_CUTOUT verb without passing any direction
(`cut_dirs==undef`), cutout is done on **all** the supported directions. When
`cut_dirs==[]` instead, the FL_CUTOUT is a no-op. In all the other cases,
cutout is performed only on the directions that are specified in the cut_dirs
parameter AND that are supported (i.e. present as list element in the
[fl_preferredCutouts()](#function-fl_preferredCutouts) property).

:memo: **NOTE:** The [fl_preferredCutouts()](#function-fl_preferredCutouts) property also modifies the behavior of the object
when it is passed as a component (via [fl_Component()](components.md#function-fl_Component)) of a 'parent' object.
In these cases, objects do not modify the bounding box of their parent along
the 'supported' directions.

**Verb implementation**

Inside a [fl_vmanage{}](3d-engine.md#module-fl_vmanage) loop, its typical usage is the following:

    ...
    cut_dirs    = cut_dirs ? cut_dirs : fl_preferredCutouts(type);
    ...
    fl_vmanage(verbs,type,octant=octant,direction=direction)
      ...
      else if ($this_verb==FL_CUTOUT) {
        fl_cutoutLoop(cut_dirs, fl_preferredCutouts($this))
          if ($co_preferred) {
            // $co_current contain the current preferred cutout direction
            ...
          }
      }
      ...

**Parameters**

FL_CUTOUT behavior can be modified through the following parameters:

| Name      | Default | Description |
| --------- | ------- | ----------- |
| cut_dirs  | preferred cutout directors as returned by [fl_preferredCutouts()](#function-fl_preferredCutouts) property | List of semi-axes for the desired cutout directions, cutout will be actually performed on all and only the supported ones |
| cut_drift | 0       | Cutout extrusions are adjacent to the object bounding box, this parameter adds or subtracts a delta. |
| cut_trim  | undef   | 3d translation applied to children() before extrusion, when set object section is modified like the «cut» parameters does in the OpenSCAD primitive projection{} |

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                                                 |
| ------------- | --------- | --------------------------------------------------------------------------- |
| $fl_thickness | Parameter | overall thickness of the cutout surface, see also [fl_canonicalThickness()](#function-fl_canonicalThickness)       |
| $fl_tolerance | Parameter | delta added or subtracted from the object section, see [fl_canonicalTolerance()](#function-fl_canonicalTolerance)  |


---

### variable FL_DEPRECATED {#variable-FL_DEPRECATED}

__Default:__

    "FL_DEPRECATED is a test verb. **DEPRECATED**"

test verb for library development

---

### variable FL_DRAW {#variable-FL_DRAW}

__Default:__

    [FL_ADD,FL_ASSEMBLY]

composite verb serializing one ADD and ASSEMBLY operation.
See also [variable FL_ADD](#variable-FL_ADD) and [variable FL_ASSEMBLY](#variable-FL_ASSEMBLY)


---

### variable FL_DRILL {#variable-FL_DRILL}

__Default:__

    "FL_DRILL layout of predefined drill shapes (like holes with predefined screw diameter)"

Layout of predefined drill shapes.

Drills can be of two types:

- tap drill: compared to its screw, it has a smaller diameter to allow
  threading. According to a commonly used formula, the tap drill diameter
  usually can be calculated from the __nominal diameter minus the thread
  pitch__;
- clearance drill: it has a larger diameter to allow the screw to pass
  through. Usually equals to __nominal diameter plus clearance value__;

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                                    |
| ------------- | --------- | -------------------------------------------------------------- |
| $fl_thickness | Parameter | material thickness to be drilled, see also [fl_canonicalThickness()](#function-fl_canonicalThickness) |


---

### variable FL_FOOTPRINT {#variable-FL_FOOTPRINT}

__Default:__

    "FL_FOOTPRINT adds a footprint to scene, usually a simplified FL_ADD"

adds a footprint to scene, usually a simplified ADD operation (see [variable FL_ADD](#variable-FL_ADD))

---

### variable FL_HOLDERS {#variable-FL_HOLDERS}

__Default:__

    "FL_HOLDERS adds vitamine holders to the scene. **DEPRECATED**"

adds vitamine holders to the scene. **Warning** this verb is **DEPRECATED**

---

### variable FL_I {#variable-FL_I}

__Default:__

    [[1,0,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1],]

identity matrix in homogeneous coordinates

---

### variable FL_LAYOUT {#variable-FL_LAYOUT}

__Default:__

    "FL_LAYOUT layout of user passed accessories (like alternative screws)"

layout of user passed accessories (like alternative screws)

---

### variable FL_MOUNT {#variable-FL_MOUNT}

__Default:__

    "FL_MOUNT mount shape through predefined screws"

mount shape through predefined screws

---

### variable FL_O {#variable-FL_O}

__Default:__

    [0,0,0]

Origin

---

### variable FL_O0 {#variable-FL_O0}

__Default:__

    [+1,+1,+1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping first octant

---

### variable FL_O1 {#variable-FL_O1}

__Default:__

    [-1,+1,+1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 1

---

### variable FL_O2 {#variable-FL_O2}

__Default:__

    [-1,-1,+1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 2

---

### variable FL_O3 {#variable-FL_O3}

__Default:__

    [+1,-1,+1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 3

---

### variable FL_O4 {#variable-FL_O4}

__Default:__

    [+1,-1,-1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 4

---

### variable FL_O5 {#variable-FL_O5}

__Default:__

    [-1,-1,-1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 5

---

### variable FL_O6 {#variable-FL_O6}

__Default:__

    [-1,+1,-1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 6

---

### variable FL_O7 {#variable-FL_O7}

__Default:__

    [+1,+1,-1]

[Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 7

---

### variable FL_OBSOLETE {#variable-FL_OBSOLETE}

__Default:__

    "FL_OBSOLETE is a test verb. **OBSOLETE**"

test verb for library development

---

### variable FL_PAYLOAD {#variable-FL_PAYLOAD}

__Default:__

    "FL_PAYLOAD adds a box representing the payload of the shape"

adds a box representing the payload of the shape

---

### variable FL_QI {#variable-FL_QI}

__Default:__

    [+1,+1,undef]

Roman enumeration of first quadrant

---

### variable FL_QII {#variable-FL_QII}

__Default:__

    [-1,+1,undef]

Roman enumeration of quadrant 2

---

### variable FL_QIII {#variable-FL_QIII}

__Default:__

    [-1,-1,undef]

Roman enumeration of quadrant 3

---

### variable FL_QIV {#variable-FL_QIV}

__Default:__

    [+1,-1,undef]

Roman enumeration of quadrant 4

---

### variable FL_X {#variable-FL_X}

__Default:__

    [1,0,0]

X axis

---

### variable FL_Y {#variable-FL_Y}

__Default:__

    [0,1,0]

Y axis

---

### variable FL_Z {#variable-FL_Z}

__Default:__

    [0,0,1]

Z axis

---

### variable fl_FDMtolerance {#variable-fl_FDMtolerance}

__Default:__

    0.5

Recommended tolerance for FDM as stated in [How do you design snap-fit joints for 3D printing?](https://www.3dhubs.com/knowledge-base/how-design-snap-fit-joints-3d-printing/)

---

### variable fl_JNgauge {#variable-fl_JNgauge}

__Default:__

    fl_MVgauge/4

PER SURFACE distance in case of jointed parts to be doubled when applied to a diameter

---

### variable fl_MVgauge {#variable-fl_MVgauge}

__Default:__

    0.6

PER SURFACE distance in case of movable parts to be doubled when applied to a diameter

## Functions {#Functions}

---

### function fl_2 {#function-fl_2}

__Syntax:__

```text
fl_2(v)
```

transforms 3D to 2D coords by clipping Z plane

---

### function fl_3 {#function-fl_3}

__Syntax:__

```text
fl_3(v)
```

transforms homogeneous to 3D coords

---

### function fl_4 {#function-fl_4}

__Syntax:__

```text
fl_4(v)
```

transforms 3D coords to homogeneous

---

### function fl_Engine {#function-fl_Engine}

__Syntax:__

```text
fl_Engine(engine,domain)
```

Engine name constructor.

---

### function fl_Inventory {#function-fl_Inventory}

__Syntax:__

```text
fl_Inventory(objects)
```

Inventory constructor: returns «objects» after having verified that every
object has a «name» property and that names are unique inside the
inventory.

Example:

    FL_PCB_INV = fl_Inventory([
      FL_PCB_RPI4,
      FL_PCB_VIM1,
    ]);


__Parameters:__

__objects__  
list of objects


---

### function fl_R {#function-fl_R}

__Syntax:__

```text
fl_R(u,theta)
```

rotation matrix about arbitrary axis.

TODO: check with more efficient alternative [here](https://gist.github.com/kevinmoran/b45980723e53edeb8a5a43c49f134724)


__Parameters:__

__u__  
arbitrary axis

__theta__  
rotation angle around «u»


---

### function fl_Rx {#function-fl_Rx}

__Syntax:__

```text
fl_Rx(theta)
```

rotation around X matrix

---

### function fl_Rxyz {#function-fl_Rxyz}

__Syntax:__

```text
fl_Rxyz(angle)
```

composite rotation around X then Y then Z axis

---

### function fl_Ry {#function-fl_Ry}

__Syntax:__

```text
fl_Ry(theta)
```

rotation around Y matrix

---

### function fl_Rz {#function-fl_Rz}

__Syntax:__

```text
fl_Rz(theta)
```

rotation around Z matrix

---

### function fl_S {#function-fl_S}

__Syntax:__

```text
fl_S(s)
```

scale matrix in homogeneous coordinates

---

### function fl_T {#function-fl_T}

__Syntax:__

```text
fl_T(t)
```

translation matrix in homogeneous coordinates

__Parameters:__

__t__  
depending on the passed value the actual translation matrix will be:

- scalar ⇒ [t,t,t]
- 2d space vector⇒ [t.x,t.y,0]
- 3d space vector⇒ [t.x,t.y,t.z]



---

### function fl_X {#function-fl_X}

__Syntax:__

```text
fl_X(x)
```

Axis X * scalar «x». Generally used for X translation

---

### function fl_XOR {#function-fl_XOR}

__Syntax:__

```text
fl_XOR(c1,c2)
```

---

### function fl_Y {#function-fl_Y}

__Syntax:__

```text
fl_Y(y)
```

Axis Y * scalar «y». Generally used for Y translation

---

### function fl_Z {#function-fl_Z}

__Syntax:__

```text
fl_Z(z)
```

Axis Z * scalar «z». Generally used for Z translation

---

### function fl_accum {#function-fl_accum}

__Syntax:__

```text
fl_accum(v)
```

returns the arithmetical sum of the «v» components

---

### function fl_align {#function-fl_align}

__Syntax:__

```text
fl_align(from,to)
```

Applies a Rotation Matrix for aligning fl_vector A (from) to fl_vector B (to).

Taken from
[How to Calculate a Rotation Matrix to Align Vector A to Vector B in 3D](https://gist.github.com/kevinmoran/b45980723e53edeb8a5a43c49f134724)


---

### function fl_atof {#function-fl_atof}

__Syntax:__

```text
fl_atof(str)
```

Ascii string to number conversion function atof() by Jesse Campbell.

Scientific notation support added by Alexander Pruss.

Copyright © 2017, Jesse Campbell <www.jbcse.com>

SPDX-License-Identifier: [CC-BY-4.0](https://spdx.org/licenses/CC-BY-4.0.html)


---

### function fl_atoi {#function-fl_atoi}

__Syntax:__

```text
fl_atoi(str,base=10,i=0,nb=0)
```

Returns the numerical form of a string

Usage:

    echo(fl_atoi("491585"));                 // 491585
    echo(fl_atoi("-15"));                    // -15
    echo(fl_atoi("+15"));                    // 15
    echo(fl_atoi("01110", 2));               // 14
    echo(fl_atoi("D5A4", 16));               // 54692
    echo(fl_atoi("-5") + fl_atoi("10") + 5); // 10

Original code pasted from TOUL: [The OpenScad Usefull
Library](http://www.thingiverse.com/thing:1237203)

Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>

SPDX-License-Identifier: [CC-BY-4.0](https://spdx.org/licenses/CC-BY-4.0.html)


__Parameters:__

__str__  
The string to converts (representing a number)

__base__  
The base conversion of the number

| Value  | Description           |
| ------ | --------------------- |
| 2      | for binary            |
| 10     | for decimal (default) |
| 16     | for hexadecimal       |



---

### function fl_canonicalClearance {#function-fl_canonicalClearance}

__Syntax:__

```text
fl_canonicalClearance(default)
```

Clearance in canonical form (scalar). $fl_clearance can be expressed in
string form too (see [fl_parm_parse()](#function-fl_parm_parse)).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description      |
| ------------- | --------- | ---------------- |
| $fl_clearance | Parameter | scalar clearance |


__Parameters:__

__default__  
value returned when $fl_clearance is «undef»


---

### function fl_canonicalThickness {#function-fl_canonicalThickness}

__Syntax:__

```text
fl_canonicalThickness(default=0)
```

Thickness in canonical form (full semi-axis list).

The returned value is a full semi-axis number list reporting thickness along
the six semi-axes directions. This returned value is built from the
$fl_thickness variable value expressed in two possible formats:

1. simple scalar number
2. full semi-axis number list

In the first case, the returned values will be

    [
      [«scalar»,«scalar»], // -X and +X thickness
      [«scalar»,«scalar»], // -Y and +Y thickness
      [«scalar»,«scalar»]  // -Z and +Z thickness
    ]

In the second, the returned value will be the same full semi-axis number list
provided by the variable value.

Both formats can be expressed in string form too (see [fl_parm_parse()](#function-fl_parm_parse)).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                         |
| ------------- | --------- | ----------------------------------- |
| $fl_thickness | Parameter | thickness, scalar or semi-axis list |


__Parameters:__

__default__  
scalar or semi-axis list used when $fl_thickness is «undef»


---

### function fl_canonicalTolerance {#function-fl_canonicalTolerance}

__Syntax:__

```text
fl_canonicalTolerance(default=0)
```

Tolerance in canonical form (scalar). $fl_tolerance can be expressed in
string form too (see [fl_parm_parse()](#function-fl_parm_parse)).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description      |
| ------------- | --------- | ---------------- |
| $fl_tolerance | Parameter | scalar tolerance |


__Parameters:__

__default__  
value returned when $fl_tolerance is «undef»


---

### function fl_chkEngineDomain {#function-fl_chkEngineDomain}

__Syntax:__

```text
fl_chkEngineDomain(type,engine)
```

True if the «type» engine is a sub domain of «engine».

Example: if «type» has the [fl_engine()](#function-fl_engine) attribute set to "jack/barrel", the
following code

    fl_chkEngineDomain(type,"jack")

will return true.


---

### function fl_clearance {#function-fl_clearance}

__Syntax:__

```text
fl_clearance(axis,default=0)
```

Returns the clearance value along a given axis.

Since the clearance canonical form is currently a scalar, «axis» is ignored
and the result is the same as [fl_canonicalClearance()](#function-fl_canonicalClearance), except for the
default value (0 instead of «undef»).

:memo: **NOTE:** [fl_canonicalClearance()](#function-fl_canonicalClearance) keeps «undef» when $fl_clearance is not
set, since an undefined clearance can be meaningful (ex. NopSCADlib
clearance used for screw holes, see [fl_screw_clearanceD()](../vitamins/screw.md#function-fl_screw_clearanceD)).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                   |
| ------------- | --------- | ----------------------------- |
|               | Parameter | see [fl_canonicalClearance()](#function-fl_canonicalClearance)   |


__Parameters:__

__axis__  
axis for which to retrieve the clearance (currently ignored)

__default__  
value returned when $fl_clearance is «undef»


---

### function fl_connectors {#function-fl_connectors}

__Syntax:__

```text
fl_connectors(type,value)
```

---

### function fl_cumulativeSum {#function-fl_cumulativeSum}

__Syntax:__

```text
fl_cumulativeSum(v)
```

returns a vector in which each item is the sum of the previous ones

---

### function fl_currentView {#function-fl_currentView}

__Syntax:__

```text
fl_currentView()
```

returns the esoteric name associated to the current OpenSCAD view:

| Returned string  | Projection plane  |
| ---------------- | ----------------- |
| "right"          | YZ                |
| "top"            | XY                |
| "bottom"         | YX                |
| "left"           | ZY                |
| "front"          | XZ                |
| "back"           | ZX                |
| "other"          | -                 |


---

### function fl_cut_dirs {#function-fl_cut_dirs}

__Syntax:__

```text
fl_cut_dirs(value,type)
```

Helper to setup FL_CUTOUT «cut_dirs» parameter.

NOTE: this is NOT a property getter


---

### function fl_dbg_assert {#function-fl_dbg_assert}

__Syntax:__

```text
fl_dbg_assert()
```

When true debug asserts are turned on

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name        | Context   | Description          |
| ----------- | --------- | -------------------- |
| $dbg_Assert | Debug | see [fl_dbg_Context{}](#module-fl_dbg_Context) |


---

### function fl_dbg_color {#function-fl_dbg_color}

__Syntax:__

```text
fl_dbg_color()
```

When true OFL color debug is enabled

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name       | Context   | Description          |
| ---------- | --------- | -------------------- |
| $dbg_Color | Debug | see [fl_dbg_Context{}](#module-fl_dbg_Context) |


---

### function fl_dbg_components {#function-fl_dbg_components}

__Syntax:__

```text
fl_dbg_components(label)
```

checks if component «label» is marked for debugging

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name            | Context   | Description          |
| --------------- | --------- | -------------------- |
| $dbg_Components | Debug | see [fl_dbg_Context{}](#module-fl_dbg_Context) |


---

### function fl_dbg_dimensions {#function-fl_dbg_dimensions}

__Syntax:__

```text
fl_dbg_dimensions()
```

When true dimension lines are turned on

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name            | Context   | Description          |
| --------------- | --------- | -------------------- |
| $dbg_Dimensions | Debug | see [fl_dbg_Context{}](#module-fl_dbg_Context) |


---

### function fl_dbg_labels {#function-fl_dbg_labels}

__Syntax:__

```text
fl_dbg_labels()
```

When true debug labels are turned on

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name        | Context   | Description          |
| ----------- | --------- | -------------------- |
| $dbg_Labels | Debug | see [fl_dbg_Context{}](#module-fl_dbg_Context) |


---

### function fl_dbg_symbols {#function-fl_dbg_symbols}

__Syntax:__

```text
fl_dbg_symbols()
```

When true debug symbols are turned on

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name         | Context   | Description          |
| ------------ | --------- | -------------------- |
| $dbg_Symbols | Debug | see [fl_dbg_Context{}](#module-fl_dbg_Context) |


---

### function fl_debug {#function-fl_debug}

__Syntax:__

```text
fl_debug()
```

return true if any of the debug flag is turned on, false otherwise

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name | Context   | Description                                          |
| ---- | --------- | ---------------------------------------------------- |
|      | Parameter | see [fl_dbg_Context{}](#module-fl_dbg_Context) (all its variables are checked) |


---

### function fl_deprecated {#function-fl_deprecated}

__Syntax:__

```text
fl_deprecated(bad,value,replacement)
```

Deprecation warning for functions: echoes the deprecation message and
returns «value».

Example:

    function old_f(x) = fl_deprecated("old_f()",new_f(x),"new_f()");


__Parameters:__

__bad__  
deprecated item name

__value__  
value returned

__replacement__  
optional replacement name


---

### function fl_description {#function-fl_description}

__Syntax:__

```text
fl_description(type,value)
```

---

### function fl_dimensions {#function-fl_dimensions}

__Syntax:__

```text
fl_dimensions(type,value)
```

---

### function fl_dxf {#function-fl_dxf}

__Syntax:__

```text
fl_dxf(type,value)
```

---

### function fl_engine {#function-fl_engine}

__Syntax:__

```text
fl_engine(type,value)
```

---

### function fl_error {#function-fl_error}

__Syntax:__

```text
fl_error(message)
```

compose an error message

__Parameters:__

__message__  
string or vector of strings


---

### function fl_filament {#function-fl_filament}

__Syntax:__

```text
fl_filament()
```

Default color for printable items (i.e. artifacts)

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name         | Context   | Description                         |
| ------------ | --------- | ----------------------------------- |
| $fl_filament | Parameter | color name, "DodgerBlue" when undef |


---

### function fl_get {#function-fl_get}

__Syntax:__

```text
fl_get(type,key,default)
```

Mandatory property getter with default value when not found

Never return undef.

| type    | key     | default | key found | result    | semantic |
| ------- | ------- | ------- | --------- | --------- | -------- |
| defined | defined | *       | true      | value     | GETTER   |
| defined | defined | defined | false     | default   | GETTER   |

**ERROR** in all the other cases


---

### function fl_grey {#function-fl_grey}

__Syntax:__

```text
fl_grey(n)
```

Generate a shade of grey to pass to color().

---

### function fl_has {#function-fl_has}

__Syntax:__

```text
fl_has(type,property,check=function(value)true)
```

---

### function fl_height {#function-fl_height}

__Syntax:__

```text
fl_height(type)
```

---

### function fl_holes {#function-fl_holes}

__Syntax:__

```text
fl_holes(type,value)
```

---

### function fl_inv_lookup {#function-fl_inv_lookup}

__Syntax:__

```text
fl_inv_lookup(inventory,name)
```

Returns the object in «inventory» whose name is equal to «name», undef when
not found. Since names are unique inside an inventory (see [fl_Inventory()](#function-fl_Inventory)),
an error is raised when more than one object is found.


---

### function fl_inv_names {#function-fl_inv_names}

__Syntax:__

```text
fl_inv_names(inventory)
```

returns the list of the object names present in «inventory»

---

### function fl_isEven {#function-fl_isEven}

__Syntax:__

```text
fl_isEven(n)
```

true when n is even

---

### function fl_isMultiple {#function-fl_isMultiple}

__Syntax:__

```text
fl_isMultiple(n,m)
```

true when n is multiple of m

---

### function fl_isOdd {#function-fl_isOdd}

__Syntax:__

```text
fl_isOdd(n)
```

true when n is odd

---

### function fl_isOrthogonal {#function-fl_isOrthogonal}

__Syntax:__

```text
fl_isOrthogonal(a,b)
```

---

### function fl_isParallel {#function-fl_isParallel}

__Syntax:__

```text
fl_isParallel(a,b,exact=true)
```

---

### function fl_isSet {#function-fl_isSet}

__Syntax:__

```text
fl_isSet(flag,list)
```

return true if «flag» is present in «list».
TODO: make a case insensitive option


---

### function fl_list_AND {#function-fl_list_AND}

__Syntax:__

```text
fl_list_AND(a,b,index_only=false)
```

Logic AND between two lists.

Example:

    a         = [   +X,+Y,-Y,-Z],
    b         = [-X      ,-Y,-Z],
    result    = fl_list_AND(a,b),
    expected  = [-Y,-Z]



---

### function fl_list_PropertyFilter {#function-fl_list_PropertyFilter}

__Syntax:__

```text
fl_list_PropertyFilter(key,select,default,transform=function(_value_)_value_,epsilon=$FL_EPSILON)
```

Filter constructor for [fl_list_filter()](#function-fl_list_filter) to be used on list of 'objects'.

NOTE: a list of 'objects' is a list in which each elementi is a [key,value] list.


__Parameters:__

__key__  
Key to be searched in an item. When used the standard property keys
the property getter can be used for retrieving the keys like in the
following examples.

example 1: property key for the knurl nuts 'thread' type

    [fl_knut_thread()](../vitamins/knurl_nuts.md#function-fl_knut_thread)[0]

example 2: property key for general 'nominal' property

    [fl_nominal()](#function-fl_nominal)[0]



__select__  
property selection in form `[operator,value]` where «operator» can be:

- "="      : equal to
- "≅"      : approximately equal to
- "<"      : less than
- "≤"|"<=" : less than or equal to
- ">"      : greater than
- "≥"|">=" : greater than or equal to
- "≠"|"!=" : not equal to

a scalar <value> means ["=",value]



---

### function fl_list_ValueFilter {#function-fl_list_ValueFilter}

__Syntax:__

```text
fl_list_ValueFilter(getter,select,default,transform=function(_value_)_value_,epsilon=$FL_EPSILON)
```

__Parameters:__

__getter__  
Key to be searched in an item. When used the standard property keys
the property getter can be used for retrieving the keys like in the
following examples.

example 1: property key for the knurl nuts 'thread' type

    [fl_knut_thread()](../vitamins/knurl_nuts.md#function-fl_knut_thread)[0]

example 2: property key for general 'nominal' property

    [fl_nominal()](#function-fl_nominal)[0]



__select__  
property selection in form `[operator,value]` where «operator» can be:

- "="      : equal to
- "≅"      : approximately equal to
- "<"      : less than
- "≤"|"<=" : less than or equal to
- ">"      : greater than
- "≥"|">=" : greater than or equal to
- "≠"|"!=" : not equal to

a scalar <value> means ["=",value]



---

### function fl_list_filter {#function-fl_list_filter}

__Syntax:__

```text
fl_list_filter(list,filter)
```

return the items from «list» matching a list of conditions.

example 1: filter out numbers from a list of heterogeneous values

    heters = ["a", 4, -1, false, 5, "a string"];
    nums   = fl_list_filter(heters,function(item) is_num(item));

the returned list «nums» is equal to `[4, -1, 5]`

example 2: include only items matching two conditions executed in sequence:

1. is a number
2. is positive

    let(
      list      = ["a", 4, -1, false, 5, "a string"],
      expected  = [4,5],
      result    = fl_list_filter(list,[
        function(item) is_num(item),// check if number (first)
        function(item) item>0       // check if positive (last)
      ])
    ) assert(result==expected,result) echo(result=result);

:memo: **NOTE:** filter execution order is the same of their occurrence in
«filters». In the example above the list is first reduced to just the
numbers, then each remaining item is checked for positiveness.


__Parameters:__

__list__  
the list to be filtered

__filter__  
either a function literal or a list of function literals called on each «list» item


---

### function fl_list_flatten {#function-fl_list_flatten}

__Syntax:__

```text
fl_list_flatten(list)
```

recursively flatten infinitely nested list

---

### function fl_list_has {#function-fl_list_has}

__Syntax:__

```text
fl_list_has(list,item)
```

---

### function fl_list_head {#function-fl_list_head}

__Syntax:__

```text
fl_list_head(list,n)
```

Returns the «list» head according to «n»:

- n>0: returns the first «n» elements of «list»
- n<0: returns «list» minus the last «n» items
- n==0: returns []

example:

    list=[1,2,3,4,5,6,7,8,9,10]
    fl_list_head(list,3)==[1,2,3]

example:

    list=[1,2,3,4,5,6,7,8,9,10]
    fl_list_head(list,-7)==[1,2,3]


---

### function fl_list_max {#function-fl_list_max}

__Syntax:__

```text
fl_list_max(list,score=function(item)item)
```

Return the «list» item with max score. Return undef if «list» is empty.


__Parameters:__

__score__  
function that assigns a score to an element in the «list»: default to item
itself.



---

### function fl_list_medianIndex {#function-fl_list_medianIndex}

__Syntax:__

```text
fl_list_medianIndex(l)
```

calculates the median INDEX of a list


---

### function fl_list_min {#function-fl_list_min}

__Syntax:__

```text
fl_list_min(list,score=function(item)item)
```

Return the «list» item with min score. Return undef if «list» is empty.


__Parameters:__

__score__  
function that assigns a score to an element in the «list»: default to item
itself.



---

### function fl_list_organize {#function-fl_list_organize}

__Syntax:__

```text
fl_list_organize(list,range,func)
```

Groups the «list» items by the value returned by «func»: returns a list
with a row for each «range» value, each row containing the items for which
«func» returns that value.

example:

      list = [
        ["first", 7],
        ["second",9],
        ["third", 9],
        ["fourth",2],
        ["fifth", 2],
      ];

      result   = fl_list_organize(list=list, range=[0:10], func=function(item) item[1]);

is functionally equal to:

      result = [
        [], //  0
        [], //  1
        [   //  2
          ["fourth", 2],
          ["fifth",  2]
        ],
        [], // 3
        [], // 4
        [], // 5
        [], // 6
        [   // 7
          ["first", 7]
        ],
        [], // 8
        [   // 9
          ["second", 9], ["third", 9]
        ],
        []  // 10
      ];


---

### function fl_list_pack {#function-fl_list_pack}

__Syntax:__

```text
fl_list_pack(left,right)
```

pack two list in a new one like in the following code:

    labels = ["label 1", "label 2", "label 3", "label 4"];
    values = [1, 2, 3];
    result = fl_list_pack(labels,values);

if equivalent to:

    result = [
      ["label 1",  1     ],
      ["label 2",  2     ],
      ["label 3",  3     ],
      ["label 4",  undef ]
    ]


---

### function fl_list_sort {#function-fl_list_sort}

__Syntax:__

```text
fl_list_sort(vec,cmp=function(e1,e2)(e1-e2))
```

quick sort «vec» (from [oampo/missile](https://github.com/oampo/missile))

---

### function fl_list_sub {#function-fl_list_sub}

__Syntax:__

```text
fl_list_sub(list,from,to)
```

returns a sub list

---

### function fl_list_tail {#function-fl_list_tail}

__Syntax:__

```text
fl_list_tail(list,n)
```

Returns the «list» tail according to «n»:

- n>0: returns the last «n» elements of «list»
- n<0: returns «list» minus the first «n» items
- n==0: returns []

example:

    list=[1,2,3,4,5,6,7,8,9,10]
    fl_list_tail(list,3)==[8,9,10]

example:

    list=[1,2,3,4,5,6,7,8,9,10]
    fl_list_tail(list,-7)==[8,9,10]


---

### function fl_list_transform {#function-fl_list_transform}

__Syntax:__

```text
fl_list_transform(list,M,in=function(p)p,out=function(p)p)
```

Transforms each item in «list» applying the homogeneous transformation matrix
«M». By default the in() and out() lambdas manage 3d points, but overloading
them it is possible to manage different input/output formats like in the
following example:

    // list of 2d points
    list    = [[1,2],[3,4],[5,6]];
    // desired translation in 2d space
    t       = [1,2];
    // translation matrix
    M       = fl_T(t);
    result  = fl_list_transform(
      list,
      M,
      // extend a 2d point into 3d space plane Z==0
      function(2d) [2d.x,2d.y,0],
      // conversion from 3d to 2d space again
      function(3d) [3d.x,3d.y]
    );
    // «expected» result is a list of translated 2d points
    expected = [for(item=list) item+t];
    assert(result==expected);



---

### function fl_list_unique {#function-fl_list_unique}

__Syntax:__

```text
fl_list_unique(dict)
```

strips duplicates from a «dict»

---

### function fl_material {#function-fl_material}

__Syntax:__

```text
fl_material(type,value,default)
```

---

### function fl_name {#function-fl_name}

__Syntax:__

```text
fl_name(type,value)
```

---

### function fl_native {#function-fl_native}

__Syntax:__

```text
fl_native(type,value)
```

When present and true indicates the object is an OFL one.

:memo: **NOTE:** true for all the objects created by the OFL library. When used as a
getter on OFL alien objects it returns 'false'.


---

### function fl_new_property {#function-fl_new_property}

__Syntax:__

```text
fl_new_property(type,key,new,default,mandatory)
```

Property getter with default value when not found. Depending on the stored
or default value it can return undef. When acting as a getter, a default
value == undef means that the property is mandatory (so error is returned
when key is not found).

| type    | key      | new     | mandatory   | key found | result    | semantic
| ---     | ---      | ---     | ---         | ---       | ---       | ---
| undef   | defined  | undef   | *           | *         | key       | OTHER
| undef   | defined  | defined | *           | *         | [key,new] | SETTER
| defined | defined  | *       | *           | true      | value     | GETTER
| defined | defined  | *       | undef/false | false     | default   | GETTER

**ERROR** in all the other cases


---

### function fl_nominal {#function-fl_nominal}

__Syntax:__

```text
fl_nominal(type,value)
```

---

### function fl_nopSCADlib {#function-fl_nopSCADlib}

__Syntax:__

```text
fl_nopSCADlib(type,value,default)
```

Verbatim NopSCADlib definition

---

### function fl_optProperty {#function-fl_optProperty}

__Syntax:__

```text
fl_optProperty(type,key,value,default)
```

'bipolar' optional property helper:

- type/key{/default} ↦ returns the property value (no error if property not found)
- key{/value}        ↦ returns the property [key,value] (acts as a property constructor)

This getter returns 'undef' when the key is not found and no default is passed.

| type    | key     | default | key found | result      | semantic |
| ------- | ------- | ------- | --------- | ----------- | -------- |
| undef   | defined | undef   | *         | [key,value] | SETTER   |
| defined | defined | *       | true      | value       | GETTER   |
| defined | defined | *       | false     | default     | GETTER   |

**ERROR** in all the other cases


---

### function fl_optional {#function-fl_optional}

__Syntax:__

```text
fl_optional(type,key,default)
```

Optional getter, no error when property is not found.

Return «default» when «type» is undef or empty, or when «key» is not found.
When the property value is a function literal, the returned value is the
result of its invocation with «type», «key» and «default» as parameters
(see also [fl_get()](#function-fl_get)).

| type    | key     | default | key found | result    | semantic |
| ------- | ------- | ------- | --------- | --------- | -------- |
| undef   | *       | *       | *         | default   | GETTER   |
| defined | defined | *       | false     | default   | GETTER   |
| defined | defined | *       | true      | value     | GETTER   |

**ERROR** in all the other cases


---

### function fl_palette {#function-fl_palette}

__Syntax:__

```text
fl_palette(color,axis)
```

returns the canonical axis color when invoked by «axis»

    X ⟹ red
    Y ⟹ green
    Z ⟹ blue

or the corresponding color palette if invoked by «color»

:memo: **NOTE:** «axis» and «color» are mutually exclusive.


---

### function fl_parm_Octant {#function-fl_parm_Octant}

__Syntax:__

```text
fl_parm_Octant(x,y,z)
```

Constructor for the octant parameter from values as passed by customizer
(see [fl_octant()](3d-engine.md#function-fl_octant) for the semantic behind).

Each dimension can assume one out of four values:

- "undef": mapped to undef
- -1,0,+1: untouched


---

### function fl_parm_SignedPair {#function-fl_parm_SignedPair}

__Syntax:__

```text
fl_parm_SignedPair(list)
```

The function takes an unordered pair of two opposite signed values and
returns an ordered list with the negative value at position 0 and the
positive at position 1.

When the input is a scalar, its absolute value will be used for both
negative/positive values with sign flag set accordingly.

This type is used for storing semi-axis related values like - for example -
thickness values. The transformed value is still compatible with the passed
input, so can be safely forwarded to other signed-value parameters. Otoh, it
simplifies the fetch of its components once 'normalized' in fixed-form with
negative/positive parts at index 0/1 respectively.

Example 1:

    ordered    = fl_list_SignedPair([+3,-7]);

«ordered» is equal to `[-7,+3]`.

Example 2:

    ordered    = fl_list_SignedPair(-5);

«ordered» is now equal to `[-5,+5]`.

This type is used - for example - for specifying a thickness value along an
axis.


---

### function fl_parm_parse {#function-fl_parm_parse}

__Syntax:__

```text
fl_parm_parse(value)
```

Parameter context value from its string form, meant for the OpenSCAD
customizer (that can't represent «undef» nor nested lists). Non string
values are returned unchanged, so the getters of the parameter context
accept both forms (see [fl_canonicalClearance()](#function-fl_canonicalClearance), [fl_canonicalTolerance()](#function-fl_canonicalTolerance)
and [fl_canonicalThickness()](#function-fl_canonicalThickness)).

String format (blanks are ignored):

| String                 | Result                    |
| ---------------------- | ------------------------- |
| `"undef"` or `""`      | «undef»                   |
| `"0.3"`                | `0.3`                     |
| `"-z=2"`               | `[[0,0],[0,0],[2,0]]`     |
| `"±x=1, +z=2.5"`       | `[[1,1],[0,0],[0,2.5]]`   |

In the semi-axis form every comma separated item is a
`«semi-axis»=«number»` pair, «semi-axis» being a sign (`-`, `+`, `±` or
its synonym `+-`) followed by an axis letter (`x`, `y`, `z` case
insensitive). Semi-axes not listed are 0, the last item wins on repeated
ones.


__Parameters:__

__value__  
string form or value


---

### function fl_parse_diameter {#function-fl_parse_diameter}

__Syntax:__

```text
fl_parse_diameter(r,r1,d,d1,def)
```

---

### function fl_parse_l {#function-fl_parse_l}

__Syntax:__

```text
fl_parse_l(l,l1,def)
```

---

### function fl_parse_radius {#function-fl_parse_radius}

__Syntax:__

```text
fl_parse_radius(r,r1,d,d1,def)
```

---

### function fl_payload {#function-fl_payload}

__Syntax:__

```text
fl_payload(type,value)
```

pay-load bounding box, it contributes to the overall bounding box calculation

---

### function fl_pcb {#function-fl_pcb}

__Syntax:__

```text
fl_pcb(type,value)
```

---

### function fl_pop {#function-fl_pop}

__Syntax:__

```text
fl_pop(l,i=0)
```

removes till the i-indexed element from the top of list «l»

---

### function fl_preferredCutouts {#function-fl_preferredCutouts}

__Syntax:__

```text
fl_preferredCutouts(type,value,default)
```

Preferred cut-out directions in floating semi-axis list form as described in
[fl_tt_isAxisList()](traits-engine.md#function-fl_tt_isAxisList).


---

### function fl_property {#function-fl_property}

__Syntax:__

```text
fl_property(type,key,value,default)
```

'bipolar' property helper:

- type/key{/default} ↦ returns the property value (error if key not found)
- key{/value}        ↦ returns the property [key,value] (acts as a property constructor)

It concentrates property key definition reducing possible mismatch when
referring to property key in the more usual getter/setter function pair.

This getter never return undef.

| type    | key     | default | key found | result      | semantic |
| ------- | ------- | ------- | --------- | ----------- | -------- |
| undef   | defined | undef   | *         | [key,value] |  SETTER  |
| defined | defined | *       | true      | value       |  GETTER  |
| defined | defined | defined | false     | default     |  GETTER  |

**ERROR** in all the other cases


---

### function fl_push {#function-fl_push}

__Syntax:__

```text
fl_push(list,item)
```

push «item» on tail of list «l»

---

### function fl_quadraticSolve {#function-fl_quadraticSolve}

__Syntax:__

```text
fl_quadraticSolve(a,b,c,epsilon=$FL_EPSILON)
```

solves a quadratic equation ax^2+bx+c=0 through the Quadratic Formula.

---

### function fl_radius {#function-fl_radius}

__Syntax:__

```text
fl_radius(type,value)
```

---

### function fl_screw {#function-fl_screw}

__Syntax:__

```text
fl_screw(type,value)
```

---

### function fl_selectedVerbs {#function-fl_selectedVerbs}

__Syntax:__

```text
fl_selectedVerbs(object,supported)
```

Verb list selected through the runtime attributes ($FL_ADD, $FL_DRILL…):
the verbs whose attribute is not "OFF".

This is the function meant for library users writing their own scripts
(tests use [fl_test_selectedVerbs()](test-engine.md#function-fl_test_selectedVerbs) instead).

Example:

    verbs = fl_selectedVerbs(object);

where «object» declares the verbs [FL_ADD,FL_ASSEMBLY,FL_BBOX], is
functionally equivalent to the following:

    verbs = [
      if ($FL_AXES!="OFF")     FL_AXES,
      if ($FL_ADD!="OFF")      FL_ADD,
      if ($FL_ASSEMBLY!="OFF") FL_ASSEMBLY,
      if ($FL_BBOX!="OFF")     FL_BBOX,
    ];

if elsewhere the attribute variables have been set like this:

    $FL_AXES      = "OFF"
    $FL_ADD       = "OFF"
    $FL_ASSEMBLY  = "ON"
    $FL_BBOX      = "DEBUG"

«verbs» will hold the following contents:

    [FL_ASSEMBLY,FL_BBOX]

while FL_AXES and FL_ADD are ignored since their runtime attribute is "OFF".

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name       | Context   | Description                               |
| ---------- | --------- | ----------------------------------------- |
| $FL_<verb> | Root      | attribute of each checked verb            |


__Parameters:__

__object__  
object whose supported verbs (see [fl_supportedVerbs()](#function-fl_supportedVerbs)) are checked, plus
FL_AXES always implemented by the library. Ignored when «supported» is
passed.


__supported__  
explicit list of verbs to be checked, replacing the object ones (ex.
modules not managing objects): FL_AXES is NOT automatically added.



---

### function fl_size {#function-fl_size}

__Syntax:__

```text
fl_size(type)
```

---

### function fl_split {#function-fl_split}

__Syntax:__

```text
fl_split(str,sep=" ",i=0,word="",v=[])
```

Returns a vector of substrings by cutting the string `str` each time where `sep` appears.
See also: [fl_strcat()](#function-fl_strcat), str2vec()

Usage:

    str = "OpenScad is a free CAD software.";
    echo(fl_split(str));                 // ["OpenScad", "is", "a", "free", "CAD", "software."]
    echo(fl_split(str)[3]);              // "free"
    echo(fl_split("foo;bar;baz", ";"));  // ["foo", "bar", "baz"]

Original code pasted from TOUL: [The OpenScad Useful
Library](http://www.thingiverse.com/thing:1237203)

Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>

SPDX-License-Identifier: [CC-BY-4.0](https://spdx.org/licenses/CC-BY-4.0.html)


__Parameters:__

__str__  
the original string

__sep__  
The separator who cuts the string (" " by default)


---

### function fl_stl {#function-fl_stl}

__Syntax:__

```text
fl_stl(type,value)
```

---

### function fl_str_concat {#function-fl_str_concat}

__Syntax:__

```text
fl_str_concat(list)
```

return a string that is the concatenation of all the list members

---

### function fl_str_lower {#function-fl_str_lower}

__Syntax:__

```text
fl_str_lower(s)
```

---

### function fl_str_upper {#function-fl_str_upper}

__Syntax:__

```text
fl_str_upper(s)
```

---

### function fl_strcat {#function-fl_strcat}

__Syntax:__

```text
fl_strcat(v,sep="",str="",i=0,j=0)
```

Returns a string of a concatenated vector of substrings `v`, with an optionally
separator `sep` between each. See also: [fl_split()](#function-fl_split).

Usage:
    v = ["OpenScad", "is", "a", "free", "CAD", "software."];
    echo(fl_strcat(v));      // "OpenScadisafreeCADsoftware."
    echo(fl_strcat(v, " ")); // "OpenScad is a free CAD software."

Original code pasted from TOUL: [The OpenScad Useful
Library](http://www.thingiverse.com/thing:1237203)

Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>

SPDX-License-Identifier: [CC-BY-4.0](https://spdx.org/licenses/CC-BY-4.0.html)


__Parameters:__

__v__  
The vector of string to concatenate

__sep__  
A separator which will added between each substrings


---

### function fl_substr {#function-fl_substr}

__Syntax:__

```text
fl_substr(str,pos=0,len=-1,substr="")
```


Returns a substring of a string.

Usage:

    str = "OpenScad is a free CAD software.";
    echo(fl_substr(str, 12)); // "a free CAD software."
    echo(fl_substr(str, 12, 10)); // "a free CAD"
    echo(fl_substr(str, len=8)); // or fl_substr(str, 0, 8); // "OpenScad"

Original code pasted from TOUL: [The OpenScad Useful
Library](http://www.thingiverse.com/thing:1237203)

Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>

SPDX-License-Identifier: [CC-BY-4.0](https://spdx.org/licenses/CC-BY-4.0.html)


__Parameters:__

__str__  
the original string

__pos__  
(optional): the substring position (0 by default).

__len__  
(optional): the substring length (string length by default).


---

### function fl_supportedVerbs {#function-fl_supportedVerbs}

__Syntax:__

```text
fl_supportedVerbs(type,value)
```

List of the verbs supported by «type» (FL_AXES excluded, being always
implemented by the library).

[fl_vmanage{}](3d-engine.md#module-fl_vmanage) and [fl_2d_vmanage{}](2d-engine.md#module-fl_2d_vmanage) reject any unsupported verb before
generating geometry. The property is mandatory for objects managed through
them: an object without it is rejected too. It returns undef when the
property is missing.


---

### function fl_switch {#function-fl_switch}

__Syntax:__

```text
fl_switch(value,cases,otherwise)
```

implementation of switch statement as a function: when «value» matches a case,
the corresponding value is returned, undef otherwise.

example:

    value  = 2.5;
    result = fl_switch(value,[
        [2,  3.2],
        [2.5,4.0],
        [3,  4.0],
        [5,  6.4],
        [6,  8.0],
        [8,  9.6]
      ]
    );

result will be 4.0.

'case' list elements can be function literal like in the following example:

    value  = 2.5;
    result = fl_switch(value,[
        [function(e) (e<0),  "negative"],
        [0,                  "null"    ],
        [function(e) (e>0),  "positive"]
      ]
    );

result will be "positive".


__Parameters:__

__value__  
the value to be checked

__cases__  
a list with each item composed by a couple «expression result»/«value»

__otherwise__  
value returned in case of no match or when «value» is undef


---

### function fl_tag {#function-fl_tag}

__Syntax:__

```text
fl_tag(type,value)
```

---

### function fl_thick {#function-fl_thick}

__Syntax:__

```text
fl_thick(type)
```

---

### function fl_thickness {#function-fl_thickness}

__Syntax:__

```text
fl_thickness(axis,default=0)
```

Returns the thickness value along a given axis.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                         |
| ------------- | --------- | ----------------------------------- |
| $fl_thickness | Parameter | thickness, scalar or semi-axis list |


__Parameters:__

__axis__  
The axis for which to retrieve the thickness (e.g., X, Y, Z or their
equivalent form [1,0,0], [0,1,0], [0,0,1]).


__default__  
Default thickness when $fl_thickness is «undef».


---

### function fl_tolerance {#function-fl_tolerance}

__Syntax:__

```text
fl_tolerance(axis,default=0)
```

Returns the tolerance value along a given axis.

Since the tolerance canonical form is currently a scalar, «axis» is ignored
and the result is the same as [fl_canonicalTolerance()](#function-fl_canonicalTolerance).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                   |
| ------------- | --------- | ----------------------------- |
|               | Parameter | see [fl_canonicalTolerance()](#function-fl_canonicalTolerance)   |


__Parameters:__

__axis__  
axis for which to retrieve the tolerance (currently ignored)

__default__  
value returned when $fl_tolerance is «undef»


---

### function fl_transform {#function-fl_transform}

__Syntax:__

```text
fl_transform(M,v)
```

Returns M * v , actually transforming v by M.

:memo: **NOTE:** result in 3d format


__Parameters:__

__M__  
4x4 transformation matrix

__v__  
fl_vector (in homogeneous or 3d format)


---

### function fl_vector_sign {#function-fl_vector_sign}

__Syntax:__

```text
fl_vector_sign(v)
```

Defines the vector signum function as a function ℝⁿ → ℝⁿ returning
[sign(x₁), sign(x₂), …, sign(xₙ)] when v is [x₁, x₂, …, xₙ].


---

### function fl_vendor {#function-fl_vendor}

__Syntax:__

```text
fl_vendor(type,value)
```

---

### function fl_verb2modifier {#function-fl_verb2modifier}

__Syntax:__

```text
fl_verb2modifier(verb)
```

given a verb returns the corresponding modifier value

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name       | Context   | Description                                                                |
| ---------- | --------- | -------------------------------------------------------------------------- |
| $FL_<verb> | Root      | attribute of «verb» (see [Root context](../../foundation/root-context.md)) |


---

### function fl_version {#function-fl_version}

__Syntax:__

```text
fl_version()
```

---

### function fl_versionNumber {#function-fl_versionNumber}

__Syntax:__

```text
fl_versionNumber()
```

---

### function fl_versor {#function-fl_versor}

__Syntax:__

```text
fl_versor(v)
```

---

### function fl_view {#function-fl_view}

__Syntax:__

```text
fl_view(name)
```

Returns the rotation list corresponding to an OpenSCAD projection view.

Example setting OpenSCAD projection programmatically by changing the variable
$vpn value to the "top" view:

    $vpr = fl_view("top");



__Parameters:__

__name__  
one of the following esoteric names:

- "right"
- "top"
- "bottom"
- "left"
- "front"
- "back"



---

### function fl_width {#function-fl_width}

__Syntax:__

```text
fl_width(type)
```

## Modules {#Modules}

---

### module fl_align {#module-fl_align}

__Syntax:__

    fl_align(from,to)

---

### module fl_axes {#module-fl_axes}

__Syntax:__

    fl_axes(size=1,reverse=false)

this module add the local coordinate system with 2 or 3 axes according to
what specified in «size» parameter.

NOTE: to force a 2d coordinate system in place of a 3d one, is enough to
truncate the size from 3d to 2d like in the following example:

    size3d = [1,2,3];
    fl_axes(size=[size.x,size.y]);


---

### module fl_color {#module-fl_color}

__Syntax:__

    fl_color(color,alpha=1)

Set current color and alpha channel, using variable $fl_filament when «color»
is undef. When [fl_dbg_color()](#function-fl_dbg_color)==true, «color» information is ignored and the
debug modifier is applied to children(). If «color» is equal to "ignore" no
color is applied to children.


---

### module fl_dbg_Context {#module-fl_dbg_Context}

__Syntax:__

    fl_dbg_Context(labels=false,symbols=false,components,dimensions=false,assertions=false,color=true)

Debug context constructor module. This constructor setup its context special
variables according to its parameters, then executes a children() call. The
typical usage is the following:

    fl_dbg_Context(...) {
      // here the children modules invocations
      ...
    }

The debug context is constituted by the following special variables:

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name            | Context   | Description                                                                                                             |
| --------------- | --------- | ----------------------------------------------------------------------------------------------------------------------- |
| $dbg_Assert     | Debug     | (bool) when true, debug assertions are executed                                                                         |
| $dbg_Color      | Debug     | (bool) when true, [fl_color{}](#module-fl_color) will be set to debug                                                                       |
| $dbg_Components | Debug     | (string\|string list) string or list of strings equals to the component label of which debug information will be shown |
| $dbg_Dimensions | Debug     | (bool) when true, dimension lines are shown                                                                             |
| $dbg_Labels     | Debug     | (bool) when true, symbol labels are shown                                                                               |
| $dbg_Symbols    | Debug     | (bool) when true symbols are shown                                                                                      |

OFL provides also a list of getters for all the special variables used:

| Name             | Getter              |
| ---              | ---                 |
| $dbg_Assert      | [fl_dbg_assert()](#function-fl_dbg_assert)     |
| $dbg_Color       | [fl_dbg_color()](#function-fl_dbg_color)      |
| $dbg_Components  | [fl_dbg_components()](#function-fl_dbg_components) |
| $dbg_Dimensions  | [fl_dbg_dimensions()](#function-fl_dbg_dimensions) |
| $dbg_Labels      | [fl_dbg_labels()](#function-fl_dbg_labels)     |
| $dbg_Symbols     | [fl_dbg_symbols()](#function-fl_dbg_symbols)    |

See also: [fl_dbg_dump{}](#module-fl_dbg_dump).


__Parameters:__

__labels__  
when true, symbol labels are shown

__symbols__  
when true symbols are shown

__components__  
a string or a list of strings equals to the component label of which
direction information will be shown


__dimensions__  
dimension lines

__assertions__  
enable or disable assertions


---

### module fl_dbg_dump {#module-fl_dbg_dump}

__Syntax:__

    fl_dbg_dump()

Debug context dump and children() execution.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name | Context | Description                                         |
| ---- | ------- | --------------------------------------------------- |
|      | Debug   | see [fl_dbg_Context{}](#module-fl_dbg_Context) (all its variables are dumped) |


---

### module fl_deprecated {#module-fl_deprecated}

__Syntax:__

    fl_deprecated(bad,replacement)

Deprecation warning for modules: echoes the deprecation message and
executes children.

Example:

    module old_m() fl_deprecated("old_m{}","new_m{}") new_m();


__Parameters:__

__bad__  
deprecated item name

__replacement__  
optional replacement name


---

### module fl_error {#module-fl_error}

__Syntax:__

    fl_error(message,condition)

force an error if condition is false or undef

__Parameters:__

__message__  
string or vector of strings

__condition__  
error if false or undef


---

### module fl_extrude_if {#module-fl_extrude_if}

__Syntax:__

    fl_extrude_if(condition,height,convexity)

---

### module fl_kv_dump {#module-fl_kv_dump}

__Syntax:__

    fl_kv_dump(kv_list,subject)

---

### module fl_modifier {#module-fl_modifier}

__Syntax:__

    fl_modifier(behavior,reset=true)

Modifier module for verbs.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name       | Context   | Description                                                    |
| ---------- | --------- | -------------------------------------------------------------- |
| $FL_<verb> | Children  | all the verb attributes set to «behavior» when «reset» is true |


__Parameters:__

__behavior__  
"OFF","ON","ONLY","DEBUG","TRANSPARENT"


---

### module fl_overlap {#module-fl_overlap}

__Syntax:__

    fl_overlap(u1,u2,position)

Aligns children from u1 to u2 and move to position

---

### module fl_parm_dump {#module-fl_parm_dump}

__Syntax:__

    fl_parm_dump()

Parameter context dump (mainly used for debug)

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description  |
| ------------- | --------- | ------------ |
| $fl_clearance | Parameter | dumped value |
| $fl_thickness | Parameter | dumped value |
| $fl_tolerance | Parameter | dumped value |


---

### module fl_render_if {#module-fl_render_if}

__Syntax:__

    fl_render_if(condition)

when «condition» is true children are render()ed, fast CSG is used otherwise

---

### module fl_root_dump {#module-fl_root_dump}

__Syntax:__

    fl_root_dump()

Root context dump (mainly used for debug)

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name       | Context   | Description            |
| ---------- | --------- | ---------------------- |
| $FL_<verb> | Root      | dumped verb attributes |


---

### module fl_status {#module-fl_status}

__Syntax:__

    fl_status()

---

### module fl_vector {#module-fl_vector}

__Syntax:__

    fl_vector(P,outward=true,endpoint="arrow",ratio=20)

Draws a fl_vector [out|in]ward P

---

### module fl_versor {#module-fl_versor}

__Syntax:__

    fl_versor(P)

Draws a fl_versor facing point P

