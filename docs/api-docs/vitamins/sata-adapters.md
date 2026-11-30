# package vitamins/sata-adapters {#package-vitaminssata-adapters}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[vitamins/sata-adapters] --o|include| A2[vitamins/sata]
    A1 --o|use| A3[foundation/mngm-engine]
    A1 --o|use| A4[foundation/type-engine]
```

'Naive' SATA adapter definition file.

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_SADP_ELUTENG {#variable-FL_SADP_ELUTENG}

__Default:__

    let(socket=FL_SATA_POWERDATASOCKET,handle_size=[47,37,11.6],socket_size=fl_size(socket),size=[handle_size.x,handle_size.y+socket_size.z,handle_size.z],Mpd=T(-Y(FL_EPS))*Ry(180)*Rx(-90)*fl_octant(+Z-Y,type=socket))fl_Object(bbox=[[-size.x/2,-handle_size.y,-size.z/2],[size.x/2,socket_size.z,+size.z/2]],name="ELUTENG USB 3.0 TO SATA ADAPTER",engine=FL_SADP_NS,supported_verbs=[FL_ADD,FL_BBOX],others=[fl_vendor(value=[["Amazon","https://www.amazon.it/gp/product/B06XCV1W97/"]]),["handle size",handle_size],["Mpd",Mpd],["connectors",fl_conn_import(fl_connectors(socket),Mpd)],["SATA socket",socket],])

---

### variable FL_SADP_INV {#variable-FL_SADP_INV}

__Default:__

    fl_Inventory([FL_SADP_ELUTENG,])

---

### variable FL_SADP_NS {#variable-FL_SADP_NS}

__Default:__

    "sadp"

## Modules {#Modules}

---

### module fl_sata_adapter {#module-fl_sata_adapter}

__Syntax:__

    fl_sata_adapter(verbs,type,direction,octant)

__Parameters:__

__verbs__  
supported verbs: see [fl_supportedVerbs()](../foundation/core.md#function-fl_supportedVerbs), plus FL_AXES

__direction__  
desired direction [director,rotation], native direction when undef ([+X+Y+Z])

__octant__  
when undef native positioning is used


