# package vitamins/hds {#package-vitaminshds}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/hds] --o|include| A2[vitamins/sata]
    A1 --o|include| A3[vitamins/screw]
    A1 --o|use| A4[foundation/hole-engine]
    A1 --o|use| A5[foundation/mngm-engine]
```

Hard disk definition file. Specs taken from [2.5 inch Hard Drive - Geekworm
Wiki](https://wiki.geekworm.com/2.5_inch_Hard_Drive)

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_HD_EVO860 {#variable-FL_HD_EVO860}

__Default:__

    let(size=[69.85,100,7],plug=FL_SATA_POWERDATAPLUG,cid=fl_sata_powerDataCID(),specs=M3_cs_cap_screw,screw_r=screw_radius(specs),Mpd=T(-X(4.8))*fl_direction([-Y,0])*fl_octant(+Y-Z,type=plug),conns=fl_connectors(plug),pc=fl_conn_clone(conns[0],M=Mpd),dc=fl_conn_clone(conns[1],M=Mpd))fl_Object(name="Samsung V-NAND SSD 860 EVO",engine=FL_HD_NS,supported_verbs=[FL_ADD,FL_BBOX,FL_CUTOUT,FL_DRILL,FL_FOOTPRINT,FL_LAYOUT,FL_MOUNT],bbox=[[-size.x/2,0,0],[+size.x/2,+size.y,+size.z],],others=[["offset",[0,-size.y/2,-size.z/2]],["corner radius",3],fl_screw_specs(value=specs),fl_sata_plug(value=plug),fl_connectors(value=[pc,dc]),fl_holes(value=[fl_Hole([size.x/2-4.065,14,0],3,-Z,3+screw_r),fl_Hole([size.x/2-4.065,90.6,0],3,-Z,3+screw_r),fl_Hole([-size.x/2+4.065,14,0],3,-Z,3+screw_r),fl_Hole([-size.x/2+4.065,90.6,0],3,-Z,3+screw_r),fl_Hole([size.x/2,14,3],3,+X,3.5+screw_r),fl_Hole([size.x/2,90.6,3],3,+X,3.5+screw_r),fl_Hole([-size.x/2,14,3],3,-X,3.5+screw_r),fl_Hole([-size.x/2,90.6,3],3,-X,3.5+screw_r),]),["Mpd",Mpd],fl_preferredCutouts(value=[-Y]),])

---

### variable FL_HD_INV {#variable-FL_HD_INV}

__Default:__

    fl_Inventory([FL_HD_EVO860])

---

### variable FL_HD_NS {#variable-FL_HD_NS}

__Default:__

    "hd"

## Modules {#Modules}

---

### module fl_hd {#module-fl_hd}

__Syntax:__

    fl_hd(verbs=FL_ADD,type,lay_direction=[-X,+X,-Z],dri_rails=[[0,0],[0,0],[0,0]],cut_drift=0,cut_dirs,octant,direction)

Hard-drive engine.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name          | Context   | Description                                       |
| ------------- | --------- | ------------------------------------------------- |
| $fl_thickness | Parameter | thickness in fixed form [[-X,+X],[-Y,+Y],[-Z,+Z]] or scalar shortcut |
| $fl_tolerance | Parameter | Used during FL_CUTOUT, FL_DRILL and FL_FOOTPRINT  |
| $FL_ADD       | Root      | FL_ADD attribute, applied to the SATA plug footprint |
| $FL_BBOX      | Root      | FL_BBOX attribute                                 |
| $FL_FOOTPRINT | Root      | FL_FOOTPRINT attribute                            |
| $FL_LAYOUT    | Root      | FL_LAYOUT attribute                               |
| $FL_MOUNT     | Root      | FL_MOUNT attribute                                |
| $fl_thickness | Children  | FL_LAYOUT scalar thickness along hole normal      |
| $hd_screw_len | Children  | FL_LAYOUT screw length along hole normal comprehensive of hole depth and tolerance |
|               | Children  | see [fl_hole_Context{}](../foundation/hole-engine.md#module-fl_hole_Context) (FL_LAYOUT)                 |
|               | Children  | see [fl_vmanage{}](../foundation/3d-engine.md#module-fl_vmanage) Children context                 |


__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__lay_direction__  
FL_LAYOUT directions in floating semi-axis list form

__dri_rails__  
rail lengths during FL_DRILL in fixed form [[-X,+X],[-Y,+Y],[-Z,+Z]].

__cut_drift__  
FL_CUTOUT scalar drift

__cut_dirs__  
Cutout direction list in floating semi-axis list (see also [fl_tt_isAxisList()](../foundation/traits-engine.md#function-fl_tt_isAxisList)).

Example:

    cut_dirs=[+X,+Z]

in this case the ethernet plug will perform a cutout along +X and +Z.



__octant__  
when undef native positioning is used

__direction__  
desired direction [vector,rotation], native direction when undef ([+X+Y+Z])


