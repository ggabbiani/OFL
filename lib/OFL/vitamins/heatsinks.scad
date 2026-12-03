/*!
 * Heatsinks definition file.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../../ext/NopSCADlib/lib.scad>
include <../../ext/NopSCADlib/vitamins/screws.scad>

include <../foundation/core.scad>

use <../foundation/3d-engine.scad>
use <../foundation/bbox-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>

//! namespace
FL_HS_NS  = "hs";

FL_HS_PIMORONI_TOP = let(
  Tbase = 1.5, Tfluting = 8.6, Tholders = 5.5, Tchamfer = 2.3,
  size  = [56,70,Tbase+Tfluting+Tholders]
) fl_Object(
  name            = "PIMORONI Raspberry Pi 4 Heatsink Case - top",
  engine          = "Pimoroni",
  supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
  bbox            = [
    [-size.x/2, 0,      0       ],  // negative corner
    [+size.x/2, size.y, size.z  ],  // positive corner
  ],
  others          = [
    fl_screw(value=M2p5_cap_screw),
    fl_dxf(value="vitamins/pimoroni.dxf"),
    fl_vendor(value=[
        ["Amazon", "https://www.amazon.it/gp/product/B082Y21GX5/"],
      ]
    ),
    fl_preferredCutouts(value=[+Z]),

    // private/undocumented properties
    ["corner radius",     3         ],
    ["chamfer thickness", Tchamfer  ],
    ["base thickness",    Tbase     ],
    ["fluting thickness", Tfluting  ],
    ["holders thickness", Tholders  ],
    ["part",              "top"     ]
  ]
);

FL_HS_PIMORONI_BOTTOM = let(
  Tbase = 2, Tfluting = 2.3, Tholders = 3, Tchamfer = 2.3,
  size  = [56,87,Tbase+Tfluting+Tholders]
) fl_Object(
  name            = "PIMORONI Raspberry Pi 4 Heatsink Case - bottom",
  engine          = "Pimoroni",
  supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
  bbox            = [
    [-size.x/2, 0,      -size.z ],  // negative corner
    [+size.x/2, size.y, 0       ],  // positive corner
  ],
  others          = [
    fl_screw(value=M2p5_cap_screw),
    fl_dxf(value="vitamins/pimoroni.dxf"),
    fl_vendor(value=[
        ["Amazon", "https://www.amazon.it/gp/product/B082Y21GX5/"],
      ]
    ),
    fl_preferredCutouts(value=[+Y]),

    // private/undocumented properties
    ["corner radius",     3         ],
    ["chamfer thickness", Tchamfer  ],
    ["base thickness",    Tbase     ],
    ["fluting thickness", Tfluting  ],
    ["holders thickness", Tholders  ],
    ["part",              "bottom"  ]
  ]
);

FL_HS_KHADAS = let(
  Zs  =2, Zh =1, Zf=5.45,
  Zt  =2.2
) fl_Object(
  name            = "KHADAS VIM SBC Heatsink",
  engine          = "Khadas",
  supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
  bbox            = [
    [0.5,   -49.57,   0         ],  // negative corner
    [81.49,  -0.49,   Zs+Zh+Zf  ],  // positive corner
  ],
  others          = [
    fl_screw(value=M2_cap_screw),
    fl_dxf(value="vitamins/hs-khadas.dxf"),
    fl_preferredCutouts(value=[+Z]),

    // private/undocumented properties
    fl_property(key="separator height", value=Zs),
    fl_property(key="heatsink height",  value=Zh),
    fl_property(key="fin height",       value=Zf),
    fl_property(key="tooth height",     value=Zt)
  ]
);

FL_HS_INV  = fl_Inventory([FL_HS_PIMORONI_TOP, FL_HS_PIMORONI_BOTTOM, FL_HS_KHADAS]);

/*!
 * Common wrapper for different heat sink model engines.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                                      |
 * | ------------- | --------- | ---------------------------------------------------------------- |
 * | $fl_thickness | Parameter | thickness in FL_CUTOUT (see variable FL_CUTOUT)                  |
 * | $fl_tolerance | Parameter | tolerance in FL_CUTOUT and FL_FOOTPRINT (see variable FL_CUTOUT and variable FL_FOOTPRINT) |
 * | $FL_BBOX      | Root      | FL_BBOX attribute                                                |
 * | $FL_CUTOUT    | Root      | FL_CUTOUT attribute, applied to the cutout footprint             |
 * | $FL_FOOTPRINT | Root      | FL_FOOTPRINT attribute                                           |
 */
module fl_heatsink(
  //! supported verbs: see fl_supportedVerbs(), plus FL_AXES
  verbs       = FL_ADD,
  type,
  //! translation applied to cutout (default 0)
  cut_drift = 0,
  //! Cutout direction list in floating semi-axis list (see also fl_tt_isAxisList()).
  cut_dirs,
  //! when undef native positioning is used
  octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction
) {
  assert(is_list(verbs)||is_string(verbs),verbs);

  engine    = fl_engine(type);
  cut_dirs  = fl_cut_dirs(cut_dirs,type);

  module pimoroni(verb,type,direction,octant) {
    dxf       = fl_dxf(type);
    // private properties
    corner_r  = fl_get(type,"corner radius");
    chamfer_t = fl_property(type,"chamfer thickness");
    base_t    = fl_property(type,"base thickness");
    fluting_t = fl_property(type,"fluting thickness");
    holder_t  = fl_property(type,"holders thickness");
    part      = fl_property(type,"part");

    module do_add(fprint) {

      module bottom(fprint) {
        translate(Z($this_bbox[0].z))
        difference() {
          union() {
            // metal block
            translate($this_bbox[0]+[corner_r,corner_r])
              minkowski() {
                fl_cube(size=[$this_size.x-2*corner_r, $this_size.y-2*corner_r, (fprint?holder_t:0)+base_t],octant=O0);
                fl_cylinder(r1=0, r2=corner_r, h=fluting_t);
              }
            if (!fprint) // add holders, sinking by $FL_EPSILON into the block
              translate(+Z(base_t+fluting_t-$FL_EPSILON))
                linear_extrude(holder_t+$FL_EPSILON)
                  __dxf__(file=dxf,layer="0 holders");
          }
          if (!fprint) {
            // subtracts holes (pass-through)
            translate(-Z($FL_EPSILON))
              linear_extrude(base_t+fluting_t+2*$FL_EPSILON)
                __dxf__(file=dxf,layer="0 holes");
            // subtracts fluting (blind, exceeding the entry face)
            translate(-Z($FL_EPSILON))
              linear_extrude(fluting_t+$FL_EPSILON)
                __dxf__(file=dxf,layer="0 fluting");
          }
        }
      }

      module top(fprint) {
        difference() {
          union() {
            if (!fprint) // add holders, sinking by $FL_EPSILON into the block
              linear_extrude(holder_t+$FL_EPSILON)
                fl_importDxf(file=dxf,layer="0 holders");
            translate(+Z(fprint?0:holder_t)) {
              // metal block
              intersection() {
                translate($this_bbox[0]+[corner_r,corner_r])
                  minkowski() {
                    fl_cube(size=[$this_size.x-2*corner_r, $this_size.y-2*corner_r,(fprint?holder_t:0)+base_t+fluting_t-chamfer_t],octant=O0);
                    fl_cylinder(r2=0, r1=corner_r, h=chamfer_t);
                  }
                linear_extrude((fprint?holder_t:0)+base_t+fluting_t)
                  fl_importDxf(file=dxf,layer="1");
              }
            }
          }
          if (!fprint) {
            // subtracts fluting (blind, exceeding the entry face and the
            // block sides)
            translate(+Z(holder_t)) {
              resize(newsize=[0,70+2*$FL_EPSILON,0])
                translate(Z(base_t))
                  linear_extrude(fluting_t+$FL_EPSILON)
                    __dxf__(file=dxf,layer="1 fluting");
            }
            // subtracts GPIO and VIDEO bus (pass-through)
            translate(+Z(holder_t-$FL_EPSILON)) {
              linear_extrude(base_t+fluting_t+2*$FL_EPSILON)
                offset(1)
                  fl_importDxf(dxf,"gpio");
              // compenetrating «video2» by $FL_EPSILON
              linear_extrude(base_t+2*$FL_EPSILON)
                offset(0.5)
                  fl_importDxf(dxf,"video");
              translate(+Z(base_t+$FL_EPSILON))
                linear_extrude(fluting_t+$FL_EPSILON)
                  offset(0.5)
                    fl_importDxf(dxf,"video2");
            }
          }
        }
      }

      if (part=="top")
        top(fprint);
      else
        bottom(fprint);
    }

    module do_footprint()
      do_add(true,$FL_ADD=$FL_FOOTPRINT);

    if (verb==FL_ADD) {
      do_add(false);

    } else if (verb==FL_BBOX) {
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

    } else if (verb==FL_CUTOUT) {
      fl_cutoutLoop(cut_dirs, fl_preferredCutouts(type))
        if ($co_preferred)
          fl_new_cutout($this_bbox,$co_current,
            drift         = cut_drift-(part=="top"?chamfer_t:corner_r),
            $fl_tolerance = fl_tolerance($co_current),
            $fl_thickness = fl_canonicalThickness()+(part=="top"?[[0,0],[0,0],[0,chamfer_t]]:assert(part=="bottom",part)[[0,0],[0,corner_r],[0,0]])
          ) do_footprint($FL_FOOTPRINT=$FL_CUTOUT);

    } else if (verb==FL_FOOTPRINT) {
      do_footprint();

    }
  }

  module khadas(verb,type,direction,octant) {
    dxf   = fl_dxf(type);
    // private properties
    Zs  = fl_property(type,"separator height");
    Zh  = fl_property(type,"heatsink height");
    Zf  = fl_property(type,"fin height");
    Zt  = fl_property(type,"tooth height");

    module do_footprint() {
      linear_extrude(Zs+Zh)
        fl_importDxf(file=dxf,layer="heatsink");
      translate(+Z(Zh))
        translate([4.5,-7.17])
          fl_cube(size=[35,35,Zf+Zt],octant=+X-Y+Z,$FL_ADD=$FL_FOOTPRINT);
    }

    module do_add(fprint) {
      if (!fprint)
        linear_extrude(Zs)
          fl_importDxf(file=dxf,layer="separators");
      translate(+Z(fprint?0:Zs)) {
        linear_extrude((fprint?Zs:0)+Zh)
          difference() {
            fl_importDxf(file=dxf,layer="heatsink");
            if (!fprint)
              fl_importDxf(file=dxf,layer="holes");
          }
        translate(+Z(Zh)) {
          if (fprint) {
            translate([4.5,-7.17])
              fl_cube(size=[35,35,Zf+Zt],octant=+X-Y+Z);
          } else {
            linear_extrude(Zf)
              fl_importDxf(file=dxf,layer="fins");
            linear_extrude(Zt)
              fl_importDxf(file=dxf,layer="tooth");
          }
        }
      }
    }

    if (verb==FL_ADD) {
      fl_color(fl_grey(30))
        do_add(false);

    } else if (verb==FL_BBOX) {
      fl_bb_add($this_bbox);

    } else if (verb==FL_CUTOUT) {
      fl_cutoutLoop(cut_dirs, fl_preferredCutouts(type))
        if ($co_preferred)
          fl_new_cutout($this_bbox,$co_current,
            drift         = cut_drift
            // $fl_tolerance = cut_tolerance+EPSx2
          ) do_footprint($FL_FOOTPRINT=$FL_CUTOUT);

    } else if (verb==FL_FOOTPRINT) {
      // do_add(true,$FL_ADD=$FL_FOOTPRINT);
      do_footprint();

    }
  }

  fl_vmanage(verbs,type,octant,direction)
    if (engine=="Khadas")
      khadas($this_verb, type, direction, octant)
        children();
    else if (engine=="Pimoroni")
      pimoroni($this_verb, type, direction, octant)
        children();

}
