# package foundation/components {#package-foundationcomponents}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[foundation/components] --o|include| A2[foundation/bbox-engine]
```

Component package for OpenSCAD Foundation Library.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_COMP_COLOR {#variable-FL_COMP_COLOR}

__Default:__

    str(FL_COMP_NS,"/color")

[OPTIONAL string] color attribute passed to component.

:memo: **NOTE:** the semantic is component specific.


---

### variable FL_COMP_DRIFT {#variable-FL_COMP_DRIFT}

__Default:__

    str(FL_COMP_NS,"/drift")

[OPTIONAL] additional delta during component FL_CUTOUT


---

### variable FL_COMP_EXTERNAL {#variable-FL_COMP_EXTERNAL}

__Default:__

    str(FL_COMP_NS,"/external")

[OPTIONAL boolean] external components don't contribute to payload calculations


---

### variable FL_COMP_NS {#variable-FL_COMP_NS}

__Default:__

    "comp"

namespace for component package

---

### variable FL_COMP_OCTANT {#variable-FL_COMP_OCTANT}

__Default:__

    str(FL_COMP_NS,"/octant")

[OPTIONAL] component octant


---

### variable FL_COMP_SUB {#variable-FL_COMP_SUB}

__Default:__

    str(FL_COMP_NS,"/sub")

[OPTIONAL] tolerance used during component FL_FOOTPRINT difference from
parent shape


## Functions {#Functions}

---

### function fl_Component {#function-fl_Component}

__Syntax:__

```text
fl_Component(engine,position,direction,cutdirs,type,parameters)
```

__Parameters:__

__engine__  
engine to be triggered during component rendering

__position__  
**MANDATORY** 3d position

__direction__  
**MANDATORY** new coordinate system in [[direction], rotation] format

__cutdirs__  
List of floating semi-axes in the host's reference system. Defines the
cutout directions that the host object would like the component to
handle.


__parameters__  
list of optional component properties:

- FL_COMP_SUB - see [variable FL_COMP_SUB](#variable-FL_COMP_SUB)
- FL_COMP_DRIFT - see [variable FL_COMP_DRIFT](#variable-FL_COMP_DRIFT)
- FL_COMP_COLOR - see [variable FL_COMP_COLOR](#variable-FL_COMP_COLOR)
- FL_COMP_OCTANT - see [variable FL_COMP_OCTANT](#variable-FL_COMP_OCTANT)
- FL_COMP_EXTERNAL - see [variable FL_COMP_EXTERNAL](#variable-FL_COMP_EXTERNAL)



---

### function fl_comp_BBox {#function-fl_comp_BBox}

__Syntax:__

```text
fl_comp_BBox(spec_list)
```

exact calculation of the resulting bounding box out of a list of component specifications

---

### function fl_comp_actualCuts {#function-fl_comp_actualCuts}

__Syntax:__

```text
fl_comp_actualCuts(directions)
```

Returns the floating semi-axes list in the component's reference system,
defining all the cutout directions a component is called to manage.
Concretely filters the requested __host__ cut directions to a subset of the
__component__ configured ones

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name              | Context   | Description                                          |
| ----------------- | --------- | ---------------------------------------------------- |
| $comp_cutdirs     | Parameter | component cutout directions (component's reference system) |
| $comp_hostCutdirs | Parameter | component cutout directions (host's reference system) |


__Parameters:__

__directions__  
floating semi-axes list in host's reference system. «undef» stands for 'all
the configured component directions'



---

### function fl_comp_connectors {#function-fl_comp_connectors}

__Syntax:__

```text
fl_comp_connectors(component)
```

---

### function fl_comp_search {#function-fl_comp_search}

__Syntax:__

```text
fl_comp_search(type,label,comps)
```

returns the component with «label»

:memo: **NOTE:** error when label is not unique


## Modules {#Modules}

---

### module fl_comp_Context {#module-fl_comp_Context}

__Syntax:__

    fl_comp_Context(component)

Prepares the component context for children()

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name              | Context  | Description                                                   |
| ----------------- | -------- | ------------------------------------------------------------- |
| $comp_engine      | Children | engine to be triggered during component rendering             |
| $comp_position    | Children | component position                                            |
| $comp_direction   | Children | new coordinate system in [[direction], rotation] format       |
| $comp_director    | Children | new coordinate system direction vector                        |
| $comp_rotation    | Children | new coordinate system rotation value around new direction     |
| $comp_type        | Children | component type                                                |
| $comp_subtract    | Children | the tolerance to be used during component FL_FOOTPRINT difference from parent shape |
| $comp_drift       | Children | additional delta during component FL_CUTOUT                   |
| $comp_color       | Children | component color                                               |
| $comp_octant      | Children | component octant                                              |
| $comp_hostCutdirs | Children | list of floating semi-axes in the host's reference system, defining all the cutout directions a component should be able to manage. This value is needed by the host object layout engine. |
| $comp_cutdirs     | Children | list of floating semi-axes in the component's reference system, defining all the cutout directions a component should be able to manage. |


__Parameters:__

__component__  
component definition:


---

### module fl_comp_Specs {#module-fl_comp_Specs}

__Syntax:__

    fl_comp_Specs(specs)

Prepares the component specifications context for children()

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name            | Context  | Description                 |
| --------------- | -------- | --------------------------- |
| $comp_label     | Children | component label             |
| $comp_component | Children | component definition        |
|                 | Children | see [fl_comp_Context{}](#module-fl_comp_Context)       |


__Parameters:__

__specs__  
component specification: ["label",component]


