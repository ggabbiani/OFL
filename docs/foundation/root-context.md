# Root context

The **Root context** holds the OFL global attributes: the verb attributes,
controlling the behavior of each OFL verb, and the global settings, valid
for the whole model. Differently from the other contexts, *Root* context
doesn't provide an explicit constructor module, since its variables are
initialized by the library itself: each one gets its default when undefined
by the user, in the file defining the engine using it.

Root variables follow the naming convention of the global constants
(`$FL_<NAME>`) and, being global, are read directly.

## Verb attributes

The list of modifier variables with their corresponding defaults are listed
below:

| Name          | Modified verb | Default       |
| ------------- | ------------- | ------------- |
| $FL_ADD       | FL_ADD        | "ON"          |
| $FL_ASSEMBLY  | FL_ASSEMBLY   | "ON"          |
| $FL_AXES      | FL_AXES       | "ON"          |
| $FL_BBOX      | FL_BBOX       | "TRANSPARENT" |
| $FL_CUTOUT    | FL_CUTOUT     | "ON"          |
| $FL_DRILL     | FL_DRILL      | "ON"          |
| $FL_FOOTPRINT | FL_FOOTPRINT  | "ON"          |
| $FL_HOLDERS   | FL_HOLDERS    | "ON" (**DEPRECATED**) |
| $FL_LAYOUT    | FL_LAYOUT     | "ON"          |
| $FL_MOUNT     | FL_MOUNT      | "ON"          |
| $FL_PAYLOAD   | FL_PAYLOAD    | "DEBUG"       |

The possible values for these special variables are the following:

| Value       | Description                             |
| ----------- | --------------------------------------- |
| undef       | default value used                      |
| ON          | shape is added without modifications    |
| OFF         | shape is discarded                      |
| ONLY        | OpenSCAD root modifier is applied       |
| DEBUG       | OpenSCAD debug modifier is applied      |
| TRANSPARENT | OpenSCAD background modifier is applied |

## Global settings

| Name           | Default     | Defined in             | Description                                          |
| -------------- | ----------- | ---------------------- | ---------------------------------------------------- |
| $FL_RENDER     | `!$preview` | foundation/core.scad   | when true, disables preview corrections (see FL_EPS) |
| $FL_EPSILON    | 0.01        | foundation/core.scad   | overlap avoiding coplanar faces (preview and render), see [Coplanar faces and $FL_EPSILON](epsilon.md) |
| $FL_PRINT_TECH | FL_TECH_FDM | foundation/limits.scad | printing technology used by fl_techLimit()           |
