# package artifacts/caddy {#package-artifactscaddy}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[artifacts/caddy] --o|include| A2[foundation/core]
    A1 --o|use| A3[foundation/bbox-engine]
    A1 --o|use| A4[foundation/fillet]
    A1 --o|use| A5[foundation/mngm-engine]
    A1 --o|use| A6[foundation/type-engine]
```

Generic caddy artifact.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_CAD_CLEARANCE {#variable-FL_CAD_CLEARANCE}

__Default:__

    fl_JNgauge

scalar added to each internal payload dimension when $fl_clearance is undef

---

### variable FL_NS_CAD {#variable-FL_NS_CAD}

__Default:__

    "cad"

Caddy's namespace

## Functions {#Functions}

---

### function fl_Caddy {#function-fl_Caddy}

__Syntax:__

```text
fl_Caddy(medium,thick,faces,fillet=0)
```

Caddy constructor: builds a caddy object around the passed «medium».

The caddy bounding box is the medium one enlarged by clearance, fillet and
walls thickness along the passed «faces», while its payload is the medium
bounding box plus clearance and fillet.

The clearance (scalar added to each internal payload dimension) is not a
property: it is read from the $fl_clearance parameter context by
[fl_caddy{}](#module-fl_caddy). Since it affects both the bounding box and the payload, they
are function literals evaluated when retrieved (see [fl_bb_corners()](../foundation/bbox-engine.md#function-fl_bb_corners) and
[fl_payload()](../foundation/core.md#function-fl_payload)): they must be read with the same $fl_clearance passed to
[fl_caddy{}](#module-fl_caddy).

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                                                  |
| -------------- | --------- | ---------------------------------------------------------------------------- |
| $fl_clearance  | Parameter | read when bounding box and payload are retrieved, not at construction time  |


__Parameters:__

__medium__  
the carried object

__thick__  
walls thickness in the fixed form: `[[-x,+x],[-y,+y],[-z+z]]`

Passed as scalar means same thickness for all the six walls:
`[[«thick»,«thick»],[«thick»,«thick»],[«thick»«thick»]]`.

examples:

```
thick=[[0,2.5],[0,0],[5,0]]
thick=2.5
```


__faces__  
faces defined by their orthonormal axis in floating semi-axis list format

__fillet__  
fillet radius, when > 0 a fillet is inserted where needed


---

### function fl_cad_faces {#function-fl_cad_faces}

__Syntax:__

```text
fl_cad_faces(type,value)
```

faces defined by their orthonormal axis in floating semi-axis list format

---

### function fl_cad_fillet {#function-fl_cad_fillet}

__Syntax:__

```text
fl_cad_fillet(type,value)
```

fillet radius, 0 when no fillet is inserted

---

### function fl_cad_thick {#function-fl_cad_thick}

__Syntax:__

```text
fl_cad_thick(type,value)
```

walls thickness in the fixed form [[-x,+x],[-y,+y],[-z,+z]]

## Modules {#Modules}

---

### module fl_caddy {#module-fl_caddy}

__Syntax:__

    fl_caddy(verbs=FL_ADD,this,lay_verbs=[],direction,octant)

Caddy engine.

Even if not mandatory - when passed - children will be used during
FL_ADD (for drilling), FL_ASSEMBLY (for rendering) and FL_LAYOUT.

Children must implement the following verbs:

- FL_DRILL,FL_CUTOUT (used during FL_ADD, unsupported verbs are ignored:
  see [fl_ignoreUnsupportedVerbs()](../foundation/mngm-engine.md#function-fl_ignoreUnsupportedVerbs))
- FL_ADD,FL_ASSEMBLY (used during FL_ASSEMBLY, unsupported verbs are ignored)

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name           | Context   | Description                                                                |
| -------------- | --------- | -------------------------------------------------------------------------- |
| $FL_ASSEMBLY   | Root      | FL_ASSEMBLY attribute                                                      |
| $FL_BBOX       | Root      | FL_BBOX attribute                                                          |
| $FL_FOOTPRINT  | Root      | FL_FOOTPRINT attribute                                                     |
| $FL_PAYLOAD    | Root      | FL_PAYLOAD attribute                                                       |
| $fl_clearance  | Parameter | scalar added to each internal payload dimension (default FL_CAD_CLEARANCE) |
| $cad_verbs     | Children  | list of verbs to be executed by children()                                 |
| $fl_thickness  | Children  | walls thickness plus clearance and fillet, for children                    |
|                | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                                          |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__this__  
caddy object built by [fl_Caddy()](#function-fl_Caddy)

__lay_verbs__  
defines the value of $cad_verbs passed to children

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


