# package vitamins/switch {#package-vitaminsswitch}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/switch] --o|include| A2[foundation/unsafe_defs]
    A1 --o|use| A3[foundation/2d-engine]
    A1 --o|use| A4[foundation/3d-engine]
    A1 --o|use| A5[foundation/bbox-engine]
    A1 --o|use| A6[foundation/mngm-engine]
    A1 --o|use| A7[foundation/type-engine]
```

## Variables {#Variables}

---

### variable FL_SWT_INV {#variable-FL_SWT_INV}

__Default:__

    fl_Inventory([FL_SWT_USWITCH_7p2x3p4x3x2p5])

---

### variable FL_SWT_NS {#variable-FL_SWT_NS}

__Default:__

    "swt"

template namespace

---

### variable FL_SWT_USWITCH_7p2x3p4x3x2p5 {#variable-FL_SWT_USWITCH_7p2x3p4x3x2p5}

__Default:__

    let(Tbutton=1,Tshild=0.1,w=7,h=3.4,l=2.5+Tbutton)fl_Object([[-l+Tbutton,-w/2,0],[Tbutton,+w/2,h]],name="FL_SWT_USWITCH_7p2x3p4x3x2p5",supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT],others=[fl_preferredCutouts(value=[FL_X]),])

## Modules {#Modules}

---

### module fl_switch {#module-fl_switch}

__Syntax:__

    fl_switch(verbs=FL_ADD,type,cut_drift=0,cut_dirs,direction,octant)

Switch engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                    |
| ------------- | --------- | ---------------------------------------------- |
| $fl_thickness | Parameter | FL_CUTOUT thickness (see [fl_canonicalThickness()](../foundation/core.md#function-fl_canonicalThickness))  |
| $fl_tolerance | Parameter | FL_CUTOUT tolerance (see [fl_canonicalTolerance()](../foundation/core.md#function-fl_canonicalTolerance))  |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT (see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs))

__cut_drift__  
translation applied to cutout

__cut_dirs__  
FL_CUTOUT direction list. Defaults to 'preferred' cutout direction

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


