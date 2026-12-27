# Migrating from OFL 3.x to 4.0

This guide is for users of OFL 3.x who want to move their own projects to 4.0.
The reference for the old behavior is version 3.5.1.

## What changed, in numbers

Public names (modules, functions, constants and special variables) in the two
versions:

|             | Modules | Functions | Constants and variables | Total   |
| ----------- | ------- | --------- | ----------------------- | ------- |
| **3.5.1**   | 98      | 209       | 147                     | **454** |
| Kept        | 75      | 177       | 87                      | 339     |
| **Removed** | 23      | 32        | 60                      | **115** |
| **Added**   | 59      | 230       | 217                     | **506** |
| **4.0**     | 134     | 407       | 304                     | **845** |

A renamed item counts both as removed and as added.

This guide covers the **115 removed names**, each one with its present
alternative when there is one (see
[Removed names](#removed-names-and-their-alternatives)), and the kept modules
and functions whose parameters or behavior changed. The additions are
summarized in [What's new](#whats-new).

## How to proceed

1. Fix the [include paths](#installation-and-includes).
2. Check every `fl_cube{}` call: it is the main change that
   [gives no message](#changes-giving-no-message).
3. Open your model, or run it from the command line, and fix the warnings from
   the first to the last:

    ```bash
    openscad --hardwarnings -o model.stl model.scad
    ```

    OpenSCAD reports both the removed names (`Ignoring unknown module`,
    `Ignoring unknown function`, `Ignoring unknown variable`) and the removed
    parameters (`variable thick not specified as parameter`). Such parameters
    are then **ignored**: the model is still built, with the wrong geometry.
4. Compare the result with the one of the old version.

## Changes giving no message

| What                             | 3.x                              | 4.0                                 | What to do |
| -------------------------------- | -------------------------------- | ----------------------------------- | ---------- |
| `fl_cube{}` without `octant`     | placed in the first octant       | centered on the origin, like `fl_sphere{}` | pass `octant=FL_O0` to keep the old position |
| `$FL_FILAMENT`, `$FL_DEBUG`      | set the default color and the debug mode | renamed: the old names are no longer read, so assigning them changes nothing | use `$fl_filament` and `$dbg_Color` |
| `$FL_TRACE`, `$FL_SAFE`, `$FL_RENDER` | set traces, safe mode and preview corrections | removed: assigning them changes nothing | delete the assignments |
| `fl_symbol{}` without `verbs`    | draws the axes too               | draws the symbol only               | pass `[FL_ADD,FL_AXES]` |
| `fl_box{}` fastenings            | always an M3x8 knurl nut         | the shortest M3 linear knurl nut    | see the «fastenings» parameter of `fl_Box()` |
| list slices                      | `fl_sub(list,from,to)` excludes `to` | `fl_list_sub(list,from,to)` **includes** `to` | subtract 1 from `to` when renaming |

The first one, for example:

```openscad
// OFL 3.x
include <OFL/foundation/3d.scad>

fl_cube(size=[10,20,30]);
```

```openscad
// OFL 4.0
include <OFL/foundation/unsafe_defs.scad>
use <OFL/foundation/3d-engine.scad>

fl_cube(size=[10,20,30],octant=O0);
```

`O0` is the short form of `FL_O0`. The short names in `unsafe_defs.scad` can
clash with those of other libraries: when mixing them, include `core.scad` and
use the `FL_` names.

## Installation and includes

The library sources moved to `lib/OFL`, so `OPENSCADPATH` must point to the
`lib` directory of the repository. The third-party libraries (NopSCADlib,
scad-utils and Round-Anything) are now part of the distribution, and TOUL is no
longer needed.

A package whose name ends with `-engine` contains only functions and modules:
load it with `use`. The other ones can define constants too: load them with
`include`.

| 3.x                          | 4.0                                    |
| ---------------------------- | -------------------------------------- |
| `foundation/defs.scad`       | `foundation/core.scad`                 |
| `foundation/base_geo.scad`   | `foundation/core.scad`                 |
| `foundation/base_string.scad`| `foundation/core.scad`                 |
| `foundation/2d.scad`         | `foundation/2d-engine.scad`            |
| `foundation/3d.scad`         | `foundation/3d-engine.scad`            |
| `foundation/symbol.scad`     | `foundation/3d-engine.scad`            |
| `foundation/torus.scad`      | `foundation/3d-engine.scad`            |
| `foundation/tube.scad`       | `foundation/3d-engine.scad`            |
| `foundation/algo.scad`       | `foundation/algo-engine.scad`          |
| `foundation/bbox.scad`       | `foundation/bbox-engine.scad`          |
| `foundation/hole.scad`       | `foundation/hole-engine.scad`          |
| `foundation/type_trait.scad` | `foundation/traits-engine.scad`        |
| `foundation/profile.scad`    | `artifacts/profiles-engine.scad`       |
| `foundation/drawio.scad`     | removed                                |

The PCB component functions, formerly in `vitamins/pcbs.scad`, are in
`foundation/components.scad`.

## Objects and constructors

In 3.x some modules received the description of what to draw as parameters. In
4.0 the description is an object, built once by its constructor and then passed
to the module.

### Boxes

```openscad
// OFL 3.x
include <OFL/artifacts/box.scad>

$fn = 50;
fl_box(FL_ADD,size=[100,60,40],thick=2.5,radius=1.1,parts="all",tolerance=0.3);
```

```openscad
// OFL 4.0
include <OFL/artifacts/box.scad>

$fn = 50;
box = fl_Box(xsize=[100,60,40],thick=2.5,radius=1.1);
fl_box(FL_ADD,box,parts="all",$fl_clearance=0.3);
```

`size` became `xsize` (external size) and `psize` became `isize` (internal
size). As an alternative, `pload` takes the bounding box of the contents.
`preset` was removed.

### Caddies

```openscad
// OFL 3.x
include <OFL/vitamins/hds.scad>
include <OFL/artifacts/caddy.scad>

fl_caddy(FL_ADD,HD_EVO860,thick=2.5,faces=[-FL_X,+FL_X,-FL_Z],tolerance=0.2);
```

```openscad
// OFL 4.0
include <OFL/vitamins/hds.scad>
include <OFL/artifacts/caddy.scad>

caddy = fl_Caddy(FL_HD_EVO860,thick=2.5,faces=[-FL_X,+FL_X,-FL_Z]);
fl_caddy(FL_ADD,caddy,$fl_clearance=0.2);
```

The carried object must declare its supported verbs, see
[Writing your own components](#writing-your-own-components).

### Spacers

```openscad
// OFL 3.x
include <OFL/artifacts/spacer.scad>

fl_spacer([FL_ADD,FL_DRILL],h=10,d=9,thick=2,screw=M3_cap_screw);
```

```openscad
// OFL 4.0
include <OFL/artifacts/spacer.scad>

spacer = fl_Spacer(h_min=10,d_min=9,screw_size=3);
fl_spacer([FL_ADD,FL_DRILL],spacer,$fl_thickness=2);
```

Height and diameter are now minimum values: a knurl nut can increase them. The
radius `r` was removed, use the diameter.

### PCB holders

```openscad
// OFL 4.0
include <OFL/vitamins/pcbs.scad>
include <OFL/artifacts/pcb_holder.scad>

holder = fl_PCBHolder(FL_PCB_RPI4,h_min=8,knut_type="linear");
fl_pcbHolder([FL_ADD,FL_ASSEMBLY],holder);
```

This replaces `fl_pcb_holderByHoles{}`. There is no direct replacement for
`fl_pcb_holderBySize{}`: a PCB without holes can be mounted in a frame built by
`fl_pcb_Frame()`, which provides the holes, see
[pcbs](api-docs/vitamins/pcbs.md).

### Screws

`fl_screw{}` takes an object built by `fl_Screw()` from a NopSCADlib screw type:

```openscad
// OFL 3.x
include <OFL/vitamins/screw.scad>

fl_screw(FL_DRAW,M3_cap_screw,len=10,washer="default");
```

```openscad
// OFL 4.0
include <OFL/vitamins/screw.scad>

screw = fl_Screw(M3_cap_screw,length=10,head_washer="default");
fl_screw(FL_DRAW,screw,head_washer="default");
```

The accessories are `head_spring`, `head_washer`, `nut_washer`, `nut_spring` and
`nut`. When no length is given, `fl_Screw()` chooses the shortest commercial one
covering thickness and accessories.

## Runtime contexts

Parameters such as thickness, tolerance and clearance are no longer declared by
every module: they are passed through three special variables, which have the
same meaning in the whole library.

| 3.x parameters                                                     | 4.0             |
| ------------------------------------------------------------------ | --------------- |
| `thick` (material to be drilled or crossed), `cut_thick`           | `$fl_thickness` |
| `cut_tolerance`, `dri_tolerance`, `fp_gross`, `tolerance` of `fl_USB{}` | `$fl_tolerance` |
| `tolerance` of `fl_box{}` and `fl_caddy{}`                         | `$fl_clearance` |

```openscad
// OFL 3.x
include <OFL/vitamins/ethers.scad>

fl_ether([FL_ADD,FL_CUTOUT],FL_ETHER_RJ45,cut_thick=5,cut_tolerance=0.2);
```

```openscad
// OFL 4.0
include <OFL/vitamins/ethers.scad>

fl_ether([FL_ADD,FL_CUTOUT],FL_ETHER_RJ45,$fl_thickness=5,$fl_tolerance=0.2);
```

Being special variables, they reach every nested OFL module too: set them in the
call that needs them, not at the top of the file. The thickness of the object
itself, as in `fl_Box()`, is still a parameter. See
[Runtime contexts](foundation/runtime-contexts.md).

### Variables passed to children

The special variables passed to the children are now prefixed by the namespace of
the module setting them.

| Module                        | 3.x                                             | 4.0                                    |
| ----------------------------- | ----------------------------------------------- | -------------------------------------- |
| `fl_layout{}`                 | `$i`, `$first`, `$last`, `$item`, `$len`, `$size` | `$lay_i`, `$lay_first`, `$lay_last`, `$lay_item`, `$lay_len`, `$lay_size` |
| `fl_caddy{}`                  | `$verbs`, `$thick`                              | `$cad_verbs`, `$fl_thickness`          |
| `fl_hd{}`                     | `$thick`, `$length`                             | `$fl_thickness`, `$hd_screw_len`       |
| `fl_spacer{}`                 | `$spc_screw`                                    | `$spc_nominal` (size, not a screw)     |
| `fl_hole_Context{}`           | `$hole_center`                                  | `$hole_pos`                            |
| `fl_bend{}`                   | `$sheet`, `$size`, `$fid`, `$A` … `$P`          | `$bend_sheet`, `$bend_size`, `$bend_fid`, `$bend_A` … `$bend_P` |
| `fl_comp_Context{}`           | `$engine`, `$position`, `$direction`, `$director`, `$rotation`, `$type`, `$subtract`, `$drift`, `$color`, `$octant` | same names with the `$comp_` prefix |
| `fl_comp_Specs{}`             | `$label`, `$component`                          | `$comp_label`, `$comp_component`       |
| PCB holders                   | `$hld_screw`                                    | `$pcbh_screw`                          |

```openscad
// OFL 3.x
include <OFL/foundation/3d.scad>
include <OFL/vitamins/magnets.scad>

fl_layout(FL_LAYOUT,+FL_X,5,FL_MAG_DICT)
  fl_magnet(type=$item);
```

```openscad
// OFL 4.0
use <OFL/foundation/3d-engine.scad>
include <OFL/vitamins/magnets.scad>

fl_layout(FL_LAYOUT,axis=+FL_X,gap=5,types=FL_MAG_INV)
  fl_magnet(type=$lay_item);
```

The second positional parameter of `fl_layout{}` is now a layout object, so
`axis`, `gap` and `types` must be passed by name. A call in the old form stops
with an error.

### Special variables

| 3.x                   | 4.0                                                            |
| --------------------- | -------------------------------------------------------------- |
| `$FL_DEBUG`           | `$dbg_Color`, one of the [debug flags](foundation/runtime-contexts.md#debug-context) |
| `$FL_FILAMENT`        | `$fl_filament`                                                 |
| `$FL_HOLDERS`         | removed together with the `FL_HOLDERS` verb                    |
| `$FL_RENDER`          | removed, see `FL_NIL`                                          |
| `$FL_SAFE`            | removed                                                        |
| `$FL_TRACE`           | removed together with the traces                               |

## Changed parameters

Pass everything after the verbs and the object by name: the position of many
parameters changed.

| Module or function                 | Change |
| ---------------------------------- | ------ |
| `fl_cube{}`, `fl_sphere{}`, `fl_cylinder{}`, `fl_prism{}` | the second positional parameter is an object: pass `size`, `r`, `h`… by name |
| `fl_torus{}`                       | **`r` changed meaning**: the distance from the center is now `R`, while `r` (radius), `d` (diameter) or `e` (`[a,b]`, formerly `a` and `b`) define the section |
| `fl_bb_add{}`                      | `2d=true` replaced by `mode` |
| `fl_direction()`, `fl_direct{}`    | `proto` removed: the native system is always [+Z,+X] |
| `fl_modifier{}`                    | `behaviour` renamed `behavior`, `reset` removed |
| `fl_list_filter()`                 | conditions passed as function literals, see [below](#list-filters) |
| `fl_bb_vertices()`, `fl_bb_transform()` | `bbcorners` renamed `corners` |
| `fl_optional()`                    | `props` renamed `type` |
| `fl_tolerance()`                   | no longer a property: returns the current `$fl_tolerance` |
| `fl_Hole()`                        | `opts` replaced by `ldir`, `loct` and `nop_screw` |
| `fl_Countersink()`                 | built from `nominal`, `dk` (head diameter), `k` (head height) and `alpha` |
| `fl_Magnet()`, `fl_magnet{}`, `fl_PCB()` | `screw` renamed `nop_screw` (added to `fl_magnet{}`) |
| `fl_hdmi_new()`                    | `nop_type` renamed `nop` |
| `fl_ether{}`, `fl_hdmi{}`, `fl_jack{}`, `fl_pinHeader{}`, `fl_trimpot{}`, `fl_USB{}` | `cut_thick` and the tolerance replaced by the runtime context, cutout directions selected by `cut_dirs` |
| `fl_pcb{}`                         | `thick` and `cut_tolerance` replaced by the runtime context, `cut_label` by `components` |
| `fl_hd{}`                          | `thick` and `dri_tolerance` replaced by the runtime context, `add_connectors` by `$dbg_Symbols` |
| `fl_sata{}`                        | `connectors` replaced by `$dbg_Symbols` |
| `fl_psu{}`, `fl_pcb_adapter{}`     | `thick` replaced by `$fl_thickness` |

### List filters

```openscad
// OFL 3.x
include <OFL/foundation/base_string.scad>

echo(fl_list_filter([1,2,3,4],FL_EXCLUDE_ANY,[2,3]));
```

```openscad
// OFL 4.0
include <OFL/foundation/core.scad>

echo(fl_list_filter([1,2,3,4],function(item) item!=2 && item!=3));
```

## Removed names and their alternatives

"—" means that there is no alternative in 4.0.

### Foundation

| 3.x                                   | 4.0                                                    |
| ------------------------------------- | ------------------------------------------------------ |
| `fl_manage{}`                         | `fl_vmanage{}` for objects, `fl_vloop{}` and `fl_2d_vloop{}` otherwise |
| `fl_trace{}`, `fl_trace()`            | — (use `echo()`)                                       |
| `fl_director()`, `fl_rotor()`         | — (the native system is always [+Z,+X])                |
| `fl_sub()`                            | `fl_list_sub()`, whose end is included                 |
| `fl_cube_defaults()`                  | `fl_Cube()`                                            |
| `ramp()`, `step()`                    | — (internal functions)                                 |
| `dio_polyCoords{}`, `dio_polyCoords()`| —                                                      |
| `FL_EXCLUDE_ANY`, `FL_INCLUDE_ALL`    | function literals, see [List filters](#list-filters)   |
| `FL_NIL`, `NIL`                       | `$FL_EPSILON`, see [Coplanar faces](foundation/epsilon.md) |
| `FL_NIL2`, `NIL2`                     | `2*$FL_EPSILON`                                        |
| `FL_HOLDERS`                          | —                                                      |
| `$FL_DEBUG`, `$FL_FILAMENT`, `$FL_HOLDERS`, `$FL_RENDER`, `$FL_SAFE`, `$FL_TRACE` | see [Special variables](#special-variables) |

`FL_NIL` was 0 during rendering, while `$FL_EPSILON` is always 0.01: use it only
to make shapes overlap, never in dimensions.

### Artifacts

| 3.x                                            | 4.0                                    |
| ---------------------------------------------- | -------------------------------------- |
| `fl_pcb_holder{}`, `fl_pcb_holderByHoles{}`    | `fl_pcbHolder{}`                       |
| `fl_pcb_Holder()`                              | `fl_PCBHolder()`                       |
| `fl_pcb_holderBySize{}`                        | — (see [PCB holders](#pcb-holders))    |
| `fl_bb_holderByHoles()`, `fl_bb_holderBySize()`| `fl_bb_corners()` of the holder object |
| `fl_bb_spacer()`                               | `fl_bb_corners()` of the spacer object |
| `fl_spc_holeRadius()`                          | `$spc_holeR`, passed to the children of `fl_spacer{}` |
| `artifact{}`, `FL_ART_NS`, `FL_ART_DICT`       | the package template, see [Writing your own components](#writing-your-own-components) |

### Vitamins

The dictionaries were renamed as inventories, with the `_INV` suffix:

| 3.x             | 4.0                                  |
| --------------- | ------------------------------------ |
| `FL_CS_DICT`    | `FL_CS_UNI_INV`, `FL_CS_ISO_INV`     |
| `FL_ETHER_DICT` | `FL_ETHER_INV`                       |
| `FL_HDMI_DICT`  | `FL_HDMI_INV`                        |
| `FL_HD_DICT`    | `FL_HD_INV`                          |
| `FL_HS_DICT`    | `FL_HS_INV`                          |
| `FL_JACK_DICT`  | `FL_JACK_INV`                        |
| `FL_KNUT_DICT`, `FL_KNUT_DICT_1` | `fl_knut_inv()`, `fl_knut_linearInv()`, `fl_knut_spiralInv()` |
| `FL_MAG_DICT`   | `FL_MAG_INV`                         |
| `FL_PCB_DICT`   | `FL_PCB_INV`                         |
| `FL_PHDR_DICT`  | `FL_PHDR_INV`                        |
| `FL_PSU_DICT`   | `FL_PSU_INV`                         |
| `FL_SADP_DICT`  | `FL_SADP_INV`                        |
| `FL_SATA_DICT`  | `FL_SATA_INV`                        |
| `FL_SPDT_DICT`  | `FL_SPDT_INV`                        |
| `FL_USB_DICT`   | `FL_USB_INV`                         |

Countersinks. The new ones follow the UNI 5933 and ISO 10642 standards, so their
dimensions differ from the old ones:

| 3.x                                    | 4.0                              |
| -------------------------------------- | -------------------------------- |
| `FL_CS_M3`                             | `FL_CS_UNI_M3` or `FL_CS_ISO_M3` |
| `FL_CS_M4`                             | `FL_CS_UNI_M4` or `FL_CS_ISO_M4` |
| `FL_CS_M5`                             | `FL_CS_UNI_M5` or `FL_CS_ISO_M5` |
| `FL_CS_M6`                             | `FL_CS_UNI_M6` or `FL_CS_ISO_M6` |
| `FL_CS_M8`                             | `FL_CS_UNI_M8` or `FL_CS_ISO_M8` |
| `FL_CS_M10`                            | `FL_CS_UNI_M10` or `FL_CS_ISO_M10` |
| `FL_CS_M12`                            | `FL_CS_UNI_M12` or `FL_CS_ISO_M12` |
| `FL_CS_M16`                            | `FL_CS_UNI_M16` or `FL_CS_ISO_M16` |
| `FL_CS_M20`                            | `FL_CS_UNI_M20` or `FL_CS_ISO_M20` |
| `fl_cs_d()`                            | `fl_cs_dk()`                     |

Knurl nuts. The old names ended with the external diameter, the new ones start
with the thread type:

| 3.x                 | 4.0                     |
| ------------------- | ----------------------- |
| `FL_KNUT_M2x4x3p5`  | `FL_KNUT_LINEAR_M2x4`   |
| `FL_KNUT_M2x6x3p5`  | `FL_KNUT_LINEAR_M2x6`   |
| `FL_KNUT_M2x8x3p5`  | `FL_KNUT_LINEAR_M2x8`   |
| `FL_KNUT_M2x10x3p5` | `FL_KNUT_LINEAR_M2x10`  |
| `FL_KNUT_M3x4x5`    | `FL_KNUT_LINEAR_M3x4`   |
| `FL_KNUT_M3x6x5`    | `FL_KNUT_LINEAR_M3x6`   |
| `FL_KNUT_M3x8x5`    | `FL_KNUT_LINEAR_M3x8`   |
| `FL_KNUT_M3x10x5`   | `FL_KNUT_LINEAR_M3x10`  |
| `FL_KNUT_M4x4x6`    | `FL_KNUT_LINEAR_M4x4`   |
| `FL_KNUT_M4x6x6`    | `FL_KNUT_LINEAR_M4x6`   |
| `FL_KNUT_M4x8x6`    | `FL_KNUT_LINEAR_M4x8`   |
| `FL_KNUT_M4x10x6`   | `FL_KNUT_LINEAR_M4x10`  |
| `FL_KNUT_M5x6x7`    | `FL_KNUT_LINEAR_M5x6`   |
| `FL_KNUT_M5x8x7`    | `FL_KNUT_LINEAR_M5x8`   |
| `FL_KNUT_M5x10x7`   | `FL_KNUT_LINEAR_M5x10`  |
| `fl_Knut()`         | `fl_knut_Linear()`      |
| `fl_knut_search()`  | `fl_knut_select()`      |
| `fl_knut_thick()`   | `fl_thick()`            |

Everything else:

| 3.x                                            | 4.0                                           |
| ---------------------------------------------- | --------------------------------------------- |
| `pimoroni{}`                                   | `fl_heatsink{}`                               |
| `FL_HS_PIMORONI`                               | `FL_HS_PIMORONI_TOP`, `FL_HS_PIMORONI_BOTTOM` |
| `HD_EVO860`                                    | `FL_HD_EVO860`                                |
| `hd_screw_len()`                               | `$hd_screw_len`, passed to the children of `fl_hd{}` |
| `fl_hdmi_nameKV()`                             | `fl_name()`                                   |
| `fl_mag_engine()`                              | `fl_engine()`                                 |
| `fl_phdr_new()`                                | `fl_PinHeader()`                              |
| `fl_phdr_nopBBox()`                            | `fl_bb_nopPinHeader()`                        |
| `FL_PHDR_RPIGPIO`                              | `FL_PHDR_GPIOHDR`                             |
| `sata_adapter{}`                               | `fl_sata_adapter{}`                           |
| `fl_sata_dataPlug{}`, `fl_sata_powerPlug{}`, `fl_sata_powerDataPlug{}`, `sata_PowerDataSocket{}` | `fl_sata{}` |
| `fl_sata_instance()`                           | `fl_sata_plug()`, `fl_sata_sock()`            |
| `fl_sata_conns()`, `fl_sata_conn()`            | `fl_connectors()`                             |
| `fl_sata_type()`                               | —                                             |
| `fl_bb_screw()`                                | `fl_bb_corners()` of the screw object         |
| `fl_screw_size()`                              | `fl_size()` of the screw object               |
| `fl_screw_l()`                                 | `fl_screw_shaft()` of the screw object        |
| `fl_screw_lens()`                              | `fl_screw_AssemblyStack()`                    |
| `usb_A{}`, `usb_Ax1{}`, `usb_Ax2{}`, `usb_B{}`, `usb_C{}`, `usb_uA{}`, `usb_A_tongue{}`, `molex_usb_Ax1{}`, `molex_usb_Ax2{}` | `fl_USB{}` with one of the `FL_USB_TYPE_*` objects |
| `fl_USB_new()`, `fl_USB_type()`                | — (use the `FL_USB_TYPE_*` objects)           |
| `stub{}`, `FL_TEMP_NS`, `FL_TEMP_DICT`         | the package template, see below                |

## Writing your own components

`fl_manage{}` was replaced by `fl_vmanage{}`, which:

- takes the object instead of the placement matrices;
- applies the verb modifiers by itself, so `fl_modifier{}` is not needed;
- sets `$this_verb` in place of `$verb`;
- accepts only the verbs listed by the object in `supported_verbs`, so the final
  `else` is not needed. An object without this list is rejected.

```openscad
// OFL 3.x
include <OFL/foundation/3d.scad>

module plate(verbs=FL_ADD,size,direction,octant) {
  bbox  = [-size/2,size/2];
  D     = direction ? fl_direction(direction=direction,default=[+FL_Z,+FL_X]) : FL_I;
  M     = octant ? fl_octant(octant=octant,bbox=bbox) : FL_I;

  fl_manage(verbs,M,D,size) {
    if ($verb==FL_ADD)
      fl_modifier($modifier) fl_cube(size=size,octant=FL_O);
    else if ($verb==FL_BBOX)
      fl_modifier($modifier) fl_bb_add(bbox);
    else
      assert(false,str("***UNIMPLEMENTED VERB***: ",$verb));
  }
}

plate([FL_ADD,FL_BBOX],[40,20,3]);
```

```openscad
// OFL 4.0
include <OFL/foundation/core.scad>
use <OFL/foundation/3d-engine.scad>
use <OFL/foundation/type-engine.scad>

function Plate(size) = fl_Object(
  [-size/2,size/2],
  name            = "plate",
  supported_verbs = [FL_ADD,FL_BBOX]
);

module plate(verbs=FL_ADD,this,octant,direction) {
  module engine()
    if ($this_verb==FL_ADD)
      fl_cube(size=$this_size);
    else if ($this_verb==FL_BBOX)
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

  fl_vmanage(verbs,this,octant=octant,direction=direction)
    engine();
}

plate([FL_ADD,FL_BBOX],Plate([40,20,3]));
```

The files `lib/OFL/foundation/template.scad`, `lib/OFL/vitamins/template.scad`
and `lib/OFL/artifacts/template.scad` are starting points for a new package.

## What's new

The main additions. The links lead to the API documentation, unless otherwise
stated.

### New artifacts

| Addition | Description |
| -------- | ----------- |
| [DIN rails](api-docs/artifacts/din_rails.md) | TS15, TS35 and TS35D rails, plain or punched |
| [Joints](api-docs/artifacts/joints.md) | snap-fit joints with rectangular or ring section cantilevers |
| [T-nuts](api-docs/artifacts/t-nut.md) | nuts for T-slot profiles, from M3 to M6, optionally with a knurl nut |
| [T-slot profiles](api-docs/artifacts/t-profiles.md) | aluminium structural profiles, from E1515 to E4080 |

### New vitamins

| Addition | Description |
| -------- | ----------- |
| [Chips](api-docs/vitamins/chips.md) | generic integrated circuits |
| [Fans](api-docs/vitamins/fans.md) | axial fans, from 17 to 120 mm |
| [Generic vitamins](api-docs/vitamins/generic.md) | placeholders with programmable cutouts, for parts without a model |
| [IEC sockets](api-docs/vitamins/iec.md) | mains inlets and outlets, also switched and fused |
| [SD sockets](api-docs/vitamins/sd.md) | micro SD card socket |
| [Switches](api-docs/vitamins/switch.md) | micro switch |

### Extended vitamins

| Addition | Description |
| -------- | ----------- |
| [PCB frames](api-docs/vitamins/pcbs.md) | `fl_pcb_Frame()` and `fl_pcb_frame{}` give mounting holes to a PCB; components can be selected by filters |
| [Khadas VIM1](api-docs/vitamins/pcbs.md) | new PCB, with its [heat sink](api-docs/vitamins/heatsinks.md) |
| [Screws](api-docs/vitamins/screw.md) | screw objects with washers, springs and nuts, inventories and selection by size, head and length |
| [Knurl nuts](api-docs/vitamins/knurl_nuts.md) | spiral thread nuts, M2.5 linear nuts, selection by size, thread and length |
| [Countersinks](api-docs/vitamins/countersinks.md) | UNI 5933 and ISO 10642 series |
| [Pin headers](api-docs/vitamins/pin_headers.md) | female, SMT and pass-through headers |

### Foundation

| Addition | Description |
| -------- | ----------- |
| [Objects](api-docs/foundation/type-engine.md) | `fl_Object()`, common constructor of every OFL object |
| [Inventories](api-docs/foundation/core.md) | `fl_Inventory()` and `fl_inv_lookup()`, collections of objects with unique names |
| [Runtime contexts](foundation/runtime-contexts.md) (guide) | uniform handling of thickness, tolerance, clearance and debug flags |
| [`$FL_EPSILON`](foundation/epsilon.md) (guide) | how to avoid coplanar faces in boolean operations |
| [Verb management](api-docs/foundation/mngm-engine.md) | supported verbs declared by the objects and checked by the library |
| [Shape objects](api-docs/foundation/3d-engine.md) | `fl_Cube()`, `fl_Sphere()`, `fl_Cylinder()`, `fl_Prism()`, `fl_Pyramid()`: primitives usable wherever an object is expected |
| [New 3d shapes and tools](api-docs/foundation/3d-engine.md) | `fl_pyramid{}`, `fl_frame{}`, extrusions along any direction, generic cutouts, debug symbols |
| [2d geometry](api-docs/foundation/2d-engine.md) | lines, intersections, bisectors, closest points, rounded polygons |
| [Layouts](api-docs/foundation/3d-engine.md) | `fl_Layout()`, reusable layout objects, and alignment of the items |
| [Components](api-docs/foundation/components.md) | constructor and search functions for the components of a PCB |
| [Dimension lines](api-docs/foundation/dimensions.md) | drawing of dimension lines on the model |
| [Labels](api-docs/foundation/label.md) | text labels in the scene |
| [Printing limits](api-docs/foundation/limits.md) | recommended limits (walls, holes, clearances…) for the printing technology in use, currently FDM and SLS |
| [Lists, strings and colors](api-docs/foundation/core.md) | sorting, slicing, splitting, number parsing, palettes |
| [Quaternions](api-docs/foundation/quaternions.md) | first support, still incomplete |
| [Customizer helpers](api-docs/foundation/customizer-engine.md) | conversion of Customizer values |

### Project

| Addition | Description |
| -------- | ----------- |
| [Test suite](writing-tests.md) (guide) | tests generated from configuration files and run by `make` |
| `examples/app-template.scad` | starting point for a project made of several printable parts |
| API documentation | generated from the sources and published for each release |
