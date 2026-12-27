# Runtime contexts

OpenSCAD has no language construct for declaring the runtime environment a
module or function relies on: special variables (`$name`) are dynamically
scoped and silently inherited by every callee. OFL therefore defines its
runtime contexts by naming convention and documents them in the comments of
each module and function.

## Context kinds

### Root context

The OFL global attributes, see [Root context](root-context.md):

- the verb attributes (`$FL_ADD`, `$FL_DRILL`…) controlling how each verb is
  rendered;
- the global settings valid for the whole model (`$FL_EPSILON`,
  `$FL_PRINT_TECH`).

It is called *root* because it is always present, its variables being
initialized by the library itself when undefined by the user. Its variables
are global constants, so they follow the `$FL_<NAME>` naming convention and
are read directly.

### Debug context

The debug flags (`$dbg_Assert`, `$dbg_Color`, `$dbg_Components`,
`$dbg_Dimensions`, `$dbg_Labels`, `$dbg_Symbols`) enabling assertions and
debug information (symbols, labels, dimension lines…). Naming convention:
`$dbg_<Flag>`.

The context is set by its constructor fl_dbg_Context{}, generally once at the
top of the model, and read through the getters `fl_dbg_<flag>()` (ex.
fl_dbg_assert(), fl_dbg_symbols()), never directly. A module can override a
flag for a single call (ex. sata and hd engines pass `$dbg_Symbols=false` to
sub-components whose symbols are added later), see also fl_dbg_dump{}.

### Parameter context

Special variables read by a module or function as input parameters, with the
same meaning in the whole library. Naming convention: `$fl_<attribute>`.
Typical variables:

| Name          | Description | Canonical form            | Helper             |
| ------------- | ----------- | ------------------------- | ------------------ |
| $fl_thickness | thickness   | `fl_canonicalThickness()` | `fl_thickness(axis)` |
| $fl_tolerance | tolerance   | `fl_canonicalTolerance()` | `fl_tolerance(axis)` |
| $fl_clearance | clearance   | `fl_canonicalClearance()` | `fl_clearance(axis)` |

The variables are set by the caller and read through their getters, never
directly:

- the canonical form getter returns the whole value, with the default applied
  when the variable is undefined: a full semi-axis list for the thickness
  (one value per semi-axis), a scalar for tolerance and clearance. The
  clearance default is «undef», since an unset clearance is meaningful (ex.
  NopSCADlib clearance for screw holes);
- the helper returns the value along a single semi-axis, with 0 as default
  for all the three parameters. As long as the canonical form is a scalar
  (tolerance and clearance) «axis» is ignored and the helper returns the
  canonical value: code reading a scalar uses the helper, so it won't change
  if the parameter becomes geometric.

The variables can be set in string form too, meant for the OpenSCAD
customizer that can't represent «undef» nor nested lists: `"undef"`, a
number (`"0.3"`) or a list of semi-axis/value pairs (`"-z=2, ±x=1"`). The
getters convert it through fl_parm_parse(), so the string form is
transparent to the library. The tests expose the three variables in this
form in the Parameters tab of the customizer (TAB_PARAMETERS in
tests/defaults.conf).

Getters can be used anywhere in a module, inside or outside the verb loop.
Values are verb independent: a different value for a different verb is
obtained by one call per verb, each with its own parameter context.

### Children context

Special variables set by a module for its children, with a meaning defined
by the module itself. Naming convention: `$<module namespace>_<attribute>`
(ex. `$hole_n`, `$cad_verbs`, `$co_current`). There are many children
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
  - `Root`: a Root variable (verb attribute or global setting), listed only
    by the functions and modules whose purpose is to read it (ex.
    fl_modifier{}, fl_selectedVerbs(), fl_techLimit());
  - `Debug`: a debug flag set by fl_dbg_Context{} or read by its getter.
    Debug flags read by other modules/functions through the getters are not
    listed;
  - `Parameter`: a variable read as input;
  - `Children`: a variable set for the children.
- Variables already documented by their own context are not listed: the
  meaning of a Root variable (`$FL_ADD`, `$FL_EPSILON`…) is given once in
  [Root context](root-context.md), so neither forwarding a verb attribute
  (ex. `$FL_ADD=$FL_BBOX`) nor using `$FL_EPSILON` needs a row.
- Tables document the module/function **interface** only: variables read
  from the caller context and variables set for the children(). Variables set
  by a module called internally and consumed internally (ex. `$this_bbox` set
  by fl_vmanage{} for the engine, `$hole_n` set by fl_lay_holes{} for an
  internal drill) are not listed.
- `$FL_<verb>` stands for the whole set of verb attributes, when all of
  them are involved (ex. fl_verb2modifier() reading them).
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
