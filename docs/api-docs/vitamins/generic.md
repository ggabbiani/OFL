# package vitamins/generic {#package-vitaminsgeneric}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/generic] --o|include| A2[foundation/core]
    A1 --o|use| A3[foundation/2d-engine]
    A1 --o|use| A4[foundation/3d-engine]
    A1 --o|use| A5[foundation/bbox-engine]
    A1 --o|use| A6[foundation/hole-engine]
    A1 --o|use| A7[foundation/mngm-engine]
    A1 --o|use| A8[foundation/type-engine]
```

## Variables {#Variables}

---

### variable FL_GENERIC_NS {#variable-FL_GENERIC_NS}

__Default:__

    "GENERIC"

## Functions {#Functions}

---

### function fl_generic_Vitamin {#function-fl_generic_Vitamin}

__Syntax:__

```text
fl_generic_Vitamin(bbox,name,holes,ghost=true,cut_directions,engine="Generic",specs=[])
```

Generic vitamin constructor


__Parameters:__

__bbox__  
bounding box

__name__  
optional name, a default is created if 'undef'

__holes__  
optional hole list.

:memo: **NOTE:** the hole list will drive FL_DRILL operations.


__ghost__  
when true FL_ADD is a no-op.

__cut_directions__  
cut directions in floating semi-axis list format.

See also [fl_tt_isAxisList()](../foundation/traits-engine.md#function-fl_tt_isAxisList) and [fl_3d_AxisList()](../foundation/3d-engine.md#function-fl_3d_AxisList)



---

### function fl_generic_ghost {#function-fl_generic_ghost}

__Syntax:__

```text
fl_generic_ghost(type,value)
```

## Modules {#Modules}

---

### module fl_generic_vitamin {#module-fl_generic_vitamin}

__Syntax:__

    fl_generic_vitamin(verbs=FL_ADD,this,cut_drift=0,octant,direction)

Generic vitamin engine, usable when a cut out, drill or layout operation is
needed for a component not yet available as vitamin.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description |
| ------------- | --------- | ----------- |
| $fl_tolerance | Parameter | used during FL_CUTOUT |
| $fl_thickness | Parameter | Scalar or full semi axis value list for FL_CUTOUT, FL_DRILL and FL_LAYOUT thickness (see [fl_tt_isAxisVList()](../foundation/traits-engine.md#function-fl_tt_isAxisVList)). This parameter represents the surface thickness along semi-axes to be drilled and/or cut out. |
| $FL_BBOX      | Root      | FL_BBOX attribute |
|               | Children  | see [fl_hole_Context{}](../foundation/hole-engine.md#module-fl_hole_Context) (FL_LAYOUT) |
|               | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT, FL_DRILL, FL_LAYOUT (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__cut_drift__  
Scalar or full semi axis value list for translation applied to cutout
(see  [fl_tt_isAxisVList()](../foundation/traits-engine.md#function-fl_tt_isAxisVList))


__octant__  
when undef native positioning is used

__direction__  
desired direction [director,rotation], native direction when undef


