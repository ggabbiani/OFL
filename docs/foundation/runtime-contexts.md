# Runtime contexts

OpenSCAD has no language construct for declaring the runtime environment a
module or function relies on: special variables (`$name`) are dynamically
scoped and silently inherited by every callee. OFL therefore defines its
runtime contexts by naming convention and documents them in the comments of
each module and function.

## Context kinds

### Root context

The verb attributes (`$FL_ADD`, `$FL_DRILL`…) controlling how each verb is
rendered, see [Root context](root-context.md). It is called *root* because it
is always present, being defined in `foundation/core.scad`. Its variables
are global constants, so they follow the `$FL_<VERB>` naming convention.

### Parameter context

Special variables read by a module or function as input parameters, with the
same meaning in the whole library. Naming convention: `$fl_<attribute>`.
Typical variables:

| Name          | Description                                   |
| ------------- | --------------------------------------------- |
| $fl_thickness | material thickness (see fl_parm_thickness())  |
| $fl_tolerance | tolerance (see fl_parm_tolerance())           |
| $fl_clearance | clearance (see fl_parm_clearance())           |

### Children context

Special variables set by a module for its children, with a meaning defined
by the module itself. Naming convention: `$<module namespace>_<attribute>`
(ex. `$hole_n`, `$cad_thick`, `$co_current`). There are many children
contexts, ideally one for each module providing data to its children.

A children context is such only for the module setting it: a child using any
of its variables sees them as a **parameter context**.

## Documentation rule

Every module and function documents the runtime contexts it uses through a
markdown table listing the special variables by name, context and
description:

    | Name          | Context   | Description                                  |
    | ------------- | --------- | -------------------------------------------- |
    | $fl_thickness | Parameter | thickness of the drilled material            |
    | $hole_n       | Children  | hole normal                                  |
    |               | Children  | see fl_vmanage{} Children context            |

- **Context** is one of:
  - `Root`: a verb attribute read directly by the module/function (ex.
    fl_modifier{}, fl_selectedVerbs()). Root variables read only through
    fl_vmanage{} or fl_modifier{} are not listed;
  - `Parameter`: a variable read as input;
  - `Children`: a variable set for the children.
- `$FL_<verb>` stands for the whole set of verb attributes, when all of
  them are involved (ex. fl_modifier{} resetting them).
- The same variable can be listed twice, once as `Parameter` and once as
  `Children`, when it is read and then set again for the children (ex.
  fl_vmanage{} normalizing `$fl_thickness`).
- Functions list `Parameter` (and `Root`) variables only, since they have no
  children.
- Contexts inherited from another module are not copied: a row with an empty
  name refers to that module documentation (ex. `see fl_vmanage{} Children
  context`).
- OpenSCAD special variables (`$preview`, `$fn`, `$vpt`…) are not listed,
  unless necessary.
- Test-only variables are listed where used: `$test_verb` (see
  `foundation/test-engine.scad`) is a `Parameter`.
