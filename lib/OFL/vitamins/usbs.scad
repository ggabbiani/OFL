/*!
 * NopSCADlib USB definitions wrapper.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../../ext/NopSCADlib/utils/core/core.scad>
include <../foundation/unsafe_defs.scad>

use <../foundation/2d-engine.scad>
use <../foundation/3d-engine.scad>
use <../foundation/bbox-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>
use <../foundation/util.scad>

FL_USB_NS = "usb";

//*****************************************************************************
// USB properties
// when invoked by «type» parameter act as getters
// when invoked by «value» parameter act as property constructors
function fl_USB_flange(type,value)  = fl_property(type,"usb/flange",value);

//*****************************************************************************
FL_USB_TYPE_Ax1_NF_SM = let(
  // h = 6.5, l = 10, w = 13.25
  h = 5.8, l = 10, w = 13.25
) fl_Object([[-l,-w/2,0],[0,+w/2,h]],
    name    = "FL_USB_TYPE_Ax1_NF_SM",
    engine="USB/A SM",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others=[
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=false),
    ]
  );

FL_USB_TYPE_Ax1 = let(
  // from NopSCADlib usb_Ax1() module
  h=6.5, v_flange_l=4.5, bar=0,
  // from NopSCADlib usb_A() module
  l=17,w=13.25,flange_t= 0.4
) fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],
    name    = "FL_USB_TYPE_Ax1",
    engine  = "USB/Ax1",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others  = [
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=true),
    ]
  );

FL_USB_TYPE_Ax1_NF = let(
  // from NopSCADlib usb_Ax1() module
  h=6.5,
  // from NopSCADlib usb_A() module
  l=17,w=13.25,flange_t= 0.4
) fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],
    name    = "FL_USB_TYPE_Ax1_NF",
    engine  = "USB/Ax1",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others = [
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=false),
    ]
  );

FL_USB_TYPE_Ax2 = let(
  // from NopSCADlib usb_Ax2() module
  h=15.6,
  // from NopSCADlib usb_A() module
  l=17, w=13.25, flange_t=0.4
) fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],
    name    = "FL_USB_TYPE_Ax2",
    engine  = "USB/Ax2",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others  = [
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=true),
    ]
  );

FL_USB_TYPE_B   = let(
  // from NopSCADlib usb_A() module
  l=16.4, w=12.2, h=11
) fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],
    name    = "FL_USB_TYPE_B",
    engine  = "USB/B",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others = [
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=false),
    ]
  );

FL_USB_TYPE_C   = let(
  // from NopSCADlib usb_C() module
  l=7.35, w=8.94, h=3.26
) fl_Object([[-l/2,-w/2,0],[+l/2,+w/2,h]],
    name    = "FL_USB_TYPE_C",
    engine  = "USB/C",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others  = [
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=false),
    ]
  );

FL_USB_TYPE_uA = let(
  // from NopSCADlib usb_uA() module
  l = 6, iw1 = 7, h = 2.65, t = 0.4
) fl_Object([[-l/2,-(iw1+2*t)/2,0],[+l/2,+(iw1+2*t)/2,h]],
    name    = "FL_USB_TYPE_uA",
    engine  = "USB/uA",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others  = [
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=true),
    ]
  );

FL_USB_TYPE_uA_NF = let(
  // from NopSCADlib usb_uA() module
  l = 6, iw1 = 7, h = 2.65, t = 0.4
) fl_Object([[-l/2,-(iw1+2*t)/2,0],[+l/2,+(iw1+2*t)/2,h]],
    name    = "FL_USB_TYPE_uA_NF",
    engine  = "USB/uA",
    supported_verbs = [FL_ADD,FL_BBOX,FL_CUTOUT,FL_FOOTPRINT],
    others  = [
      fl_preferredCutouts(value=[+X]),
      fl_USB_flange(value=false),
    ]
  );

FL_USB_INV = fl_Inventory([
  FL_USB_TYPE_Ax1_NF_SM,
  FL_USB_TYPE_Ax1,
  FL_USB_TYPE_Ax1_NF,
  FL_USB_TYPE_Ax2,
  FL_USB_TYPE_B,
  FL_USB_TYPE_C,
  FL_USB_TYPE_uA,
  FL_USB_TYPE_uA_NF,
]);

/*!
 * USB connector engine.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                    |
 * | ------------- | --------- | ---------------------------------------------- |
 * | $FL_CUTOUT    | Root      | FL_CUTOUT attribute, applied to the cutout shape |
 * | $fl_thickness | Parameter | FL_CUTOUT thickness (see fl_canonicalThickness())  |
 * | $fl_tolerance | Parameter | FL_CUTOUT tolerance (see fl_canonicalTolerance())  |
 */
module fl_USB(
  //! supported verbs: FL_ADD, FL_AXES, FL_BBOX, FL_CUTOUT, FL_FOOTPRINT (see fl_supportedVerbs())
  verbs = FL_ADD,
  type,
  //! translation applied to cutout (default 0)
  cut_drift=0,
  //! FL_CUTOUT direction list. Defaults to all the 'supported' cutout directions
  cut_dirs,
  //! tongue color
  tongue="white",
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
) {
  assert(is_list(verbs)||is_string(verbs),verbs);
  assert(type!=undef);

  flange    = fl_USB_flange(type);
  engine    = fl_engine(type);
  cut_dirs  = fl_cut_dirs(cut_dirs,type);

  module wrap() {

    module usb_A_tongue(color) {
      l = 9;
      w = 12;
      h = 2;
      fl_color(color?color:"white")
        translate([-1, 0 , h / 2])
          rotate([90, 0, 90])
            hull() {
              linear_extrude(l - 2)
                square([w, h], center = true);
              linear_extrude(l)
                square([w - 1, h - 1], center = true);
            }
    }

    // Draw USB type A single socket
    module usb_Ax1(cutout = false,tongue="white",flange=true) {
      usb_A(h = 6.5, v_flange_l = 4.5, bar = 0, cutout = cutout, tongue=tongue, flange=flange);
    }

    // Draw USB type A dual socket
    module usb_Ax2(cutout = false,tongue="white") {
      usb_A(h = 15.6, v_flange_l = 12.15, bar = 3.4, cutout = cutout, tongue=tongue);
    }

    module usb_A(h, v_flange_l, bar, cutout, tongue, flange=true) {
        l = 17;
        w = 13.25;
        flange_t = 0.4;
        h_flange_h = 0.8;
        h_flange_l = 11;
        v_flange_h = 1;
        socket_h = (h - 2 * flange_t - bar) / 2;

        translate_z(h / 2)
            if(cutout)
                rotate([90, 0, 90])
                    rounded_rectangle([w + 2 * v_flange_h + 2 * panel_clearance,
                                      h + 2 * h_flange_h + 2 * panel_clearance, 100], r = cnc_bit_r);
            else {
                color("silver") rotate([0, 90, 0]) {
                    linear_extrude(l, center = true)
                        difference() {
                            square([h, w], center = true);

                            for(s = [-1, 1])
                                translate([s * (bar / 2 + socket_h / 2), 0])
                                    square([socket_h, w - 2 * flange_t], center = true);
                        }

                    translate_z(-l / 2 + 0.5)
                        cube([h, w, 1], center = true);

                    if (flange) translate_z(l / 2 - flange_t)
                        linear_extrude(flange_t) difference() {
                            union() {
                                square([h + 2 * h_flange_h, h_flange_l], center = true);

                                square([v_flange_l, w + 2 * v_flange_h], center = true);
                            }
                            square([h - eps, w - eps], center = true);
                        }
                    }

                    for(z = bar ?  [-1, 1] : [0])
                        translate_z(z * (bar / 2 + socket_h / 2))
                            usb_A_tongue(tongue);
                }
    }

    // Draw Molex dual USB A connector suitable for perf board
    module molex_usb_Ax2(cutout, tongue) {
        w = 15.9;
        h = 16.6;
        l = 17;
        pin_l = 2.8;
        clearance = 0.2;
        tag_l = 4.4;
        tag_r = 0.5;
        tag_w = 1.5;
        tag_t = 0.3;
        tag_p = 5.65;

        if(cutout)
            translate([0, -w / 2 - clearance, -clearance])
                cube([100, w + 2 * clearance, h + 2 * clearance]);
        else {
            color(silver)
                translate([-l / 2, 0])
                    rotate([90, 0, 90])
                        translate([-w / 2, 0]) {
                            cube([w, h, l - 9]);

                            linear_extrude(l)
                                difference() {
                                    square([w, h]);

                                    for(z = [-1, 1])
                                        translate([w / 2, h / 2 + z * 8.5 / 2])
                                            square([12.6, 5.08], center = true);
                                }
                        }

            for(z = [-1, 1])
                translate_z(h / 2 + z * 8.5 / 2)
                    usb_A_tongue(tongue);

            color(silver)
                rotate(-90) {
                    for(x = [-1.5 : 1 : 1.5], y = [0.5 : 1 : 1.5])
                        translate([inch(x / 10), -l / 2 + inch(y / 10)])
                            hull() {
                                cube([0.6, 0.3, 2 * pin_l - 2], center = true);

                                cube([0.4, 0.3, 2 * pin_l], center = true);
                            }

                    for(side = [-1, 1], end = [0, 1])
                        translate([side * w / 2, -l / 2 + tag_w / 2 + end * tag_p])
                            rotate(-side * 90)
                                hull() {
                                    translate([0, tag_l - tag_r])
                                        cylinder(r = tag_r, h = tag_t);

                                    translate([-tag_w / 2, 0])
                                        cube([tag_w, eps, tag_t]);
                                }
                }
        }
    }

    // Draw Molex USB A connector suitable for perf board
    module molex_usb_Ax1(cutout, tongue) {
        w = 15.3;
        h = 7.7;
        l = 14.5;
        pin_l = 2.8;
        clearance = 0.2;
        tag_l = 4.4;
        tag_r = 0.5;
        tag_w = 1.5;
        tag_t = 0.3;

        if(cutout)
            translate([0, -w / 2 - clearance, -clearance])
                cube([100, w + 2 * clearance, h + 2 * clearance]);
        else {
            color(silver)
                translate([-l / 2, 0])
                    rotate([90, 0, 90])
                        translate([-w / 2, 0]) {
                            cube([w, h, l - 9]);

                            linear_extrude(l)
                                difference() {
                                    square([w, h]);

                                      translate([w / 2, h / 2])
                                        square([12.6, 5.08], center = true);
                                }
                        }

            translate([-1.5, 0, h / 2])
                usb_A_tongue(tongue);

            color(silver)
                rotate(-90) {
                    for(x = [-1.5 : 1 : 1.5])
                        translate([inch(x / 10), - l / 2 + inch(0.05)])
                            hull() {
                                cube([0.6, 0.3, 2 * pin_l - 2], center = true);

                                cube([0.4, 0.3, 2 * pin_l], center = true);
                            }

                    for(side = [-1, 1])
                        translate([side * w / 2, -l / 2 + 4.2])
                            rotate(-side * 90)
                                hull() {
                                    translate([0, tag_l - tag_r])
                                        cylinder(r = tag_r, h = tag_t);

                                    translate([-tag_w / 2, 0])
                                        cube([tag_w, eps, tag_t]);
                                }
                }
        }
    }

    // Draw USB micro A connector
    module usb_uA(cutout = false, flange = true) {
        l = 6;
        iw1 = 7;
        iw2 = 5.7;
        ih1 = 1;
        ih2 = 1.85;
        h = 2.65;
        t = 0.4;
        flange_h = 3;
        flange_w = 8;

        module D() {
            hull() {
                translate([-iw1 / 2, h - t - ih1])
                    square([iw1, ih1]);

                translate([-iw2 / 2, h - t - ih2])
                    square([iw2, ih2]);
            }
        }

        if(cutout)
            rotate([90, 0, 90])
                linear_extrude(100)
                    offset((flange_h - ih2) / 2 + 2 * panel_clearance)
                        D();
        else
            color("silver") rotate([90, 0, 90]) {
                linear_extrude(l, center = true)
                    difference() {
                        offset(t)
                            D();

                        D();
                    }

                translate_z(-l / 2)
                    linear_extrude(1)
                        offset(t)
                            D();

                if (flange) translate_z(l / 2 - t)
                    linear_extrude(t) difference() {
                        union() {
                            translate([0, h - t - ih1 / 2])
                                square([flange_w, ih1], center = true);

                            // slightly wider than the hole (iw1): otherwise,
                            // once subtracted D(), the flange wings and its
                            // upper band touch in a single vertex, producing
                            // a non-manifold solid rejected by CGAL during
                            // rendering ('The given mesh is not closed!').
                            // NOTE: EPS can't be used, being 0 when rendering
                            translate([0, h / 2 + flange_h / 4])
                                square([iw1+2*0.01, flange_h / 2], center = true);

                            translate([0, h / 2 - flange_h / 4])
                                square([iw2, flange_h / 2], center = true);
                        }
                        D();
                    }
            }
    }

    // Draw USB C connector
    module usb_C(cutout = false) {
        l = 7.35;
        w = 8.94;
        h = 3.26;
        t = 0.4;
        flange_h = 3;
        flange_w = 8;

        module O()
            translate([0, h / 2])
                rounded_square([w, h], h / 2 - 0.5, center = true);

        if(cutout)
            rotate([90, 0, 90])
                linear_extrude(100)
                    offset(2 * panel_clearance)
                        O();
        else
            color("silver") rotate([90, 0, 90]) {
                linear_extrude(l, center = true)
                    difference() {
                        O();

                        offset(-t)
                            O();
                    }

                translate_z(-l / 2)
                    linear_extrude(2.51)
                        O();

            }
    }

    // Draw USB B connector
    module usb_B(cutout = false) {
        l = 16.4;
        w = 12.2;
        h = 11;
        tab_w = 5.6;
        tab_h = 3.2;
        d_h = 7.78;
        d_w = 8.45;
        d_w2 = 5;
        d_h2 = d_h - (d_w - d_w2) / 2;

        module D()
            hull() {
                translate([-d_w / 2, 0])
                    square([d_w, d_h2]);
                translate([-d_w2 /2, 0])
                    square([d_w2, d_h]);
            }


        if(cutout)
            translate([50, 0, h / 2 - panel_clearance])
                cube([100, w + 2 * panel_clearance, h + 2 * panel_clearance], center = true);
        else
            translate_z(h / 2) rotate([90, 0, 90]) {
                color("silver")  {
                    linear_extrude(l, center = true)
                        difference() {
                            square([w, h], center = true);

                        translate([0, -d_h / 2])
                            offset(delta = 0.2)
                                D();
                        }
                    translate_z(-l / 2 + 0.1)
                        cube([w, h, 0.2], center = true);
                }

                color("white") {
                    linear_extrude(l - 0.4, center = true)
                        difference() {
                            square([w - 0.2, h - 0.2], center = true);

                            translate([0, -d_h / 2])
                                difference() {
                                    D();

                                    translate([0, d_h / 2])
                                        square([tab_w, tab_h], center = true);
                                }
                        }
                    translate_z( -(l - 0.4) / 2 + 1)
                        cube([w - 0.2, h - 0.2, 2], center = true);
                }
        }
    }
    if      (engine=="USB/A SM") usb_A_sm();
    else if (engine=="USB/Ax1")  usb_Ax1(tongue=tongue,flange=flange);
    else if (engine=="USB/Ax2")  usb_Ax2(tongue=tongue);
    else if (engine=="USB/B")    usb_B();
    else if (engine=="USB/C")    usb_C();
    else if (engine=="USB/uA")   usb_uA(flange=flange);
    else assert(false,engine);
  }

  module usb_A_sm() {
    Tshield = 0.35;
    Rext    = 0.32;
    Rint    = Rext-0.1;

    module tongue() {
      l = 8.38;
      w = 11.10;
      h = 1.84;

      translate([-l, 0 , h / 2])
        hull() {
          fl_linear_extrude(length=(l-2),direction=[FL_X,90])
            fl_square(size=[w, h]);

          fl_linear_extrude(length=l,direction=[FL_X,90])
            fl_square(size=[w - 1, h - 1]);
        }
    }

    module do_add() {
      translate(+Z($this_size.z/2)) {
        fl_color("silver")
          fl_linear_extrude(length=$this_size.x,direction=[-FL_X,0])
            difference() {
              fl_square(size=[$this_size.z,$this_size.y],corners=Rext);
              fl_square(size=[$this_size.z-2*Tshield,$this_size.y-2*Tshield],corners=Rint);
            }
        fl_color(tongue)
          tongue();
        fl_color(fl_grey(30))
          translate(-fl_X($this_size.x-Tshield))
            fl_linear_extrude(length=Tshield,direction=[-FL_X,0])
              fl_square(size=[$this_size.z-2*Tshield,$this_size.y-2*Tshield],corners=Rint);
      }
    }

    do_add();
  }

  fl_vmanage(verbs,type,octant=octant,direction=direction)
    if ($this_verb==FL_ADD) {
        wrap();

    } else if ($this_verb==FL_BBOX) {
      fl_bb_add($this_bbox);

    } else if ($this_verb==FL_CUTOUT) {
      fl_cutoutLoop(cut_dirs,fl_preferredCutouts(type))
        if ($co_preferred)
          fl_new_cutout($this_bbox,$co_current,drift=cut_drift)
            wrap($FL_ADD=$FL_CUTOUT);

    } else if ($this_verb==FL_FOOTPRINT) {
      // FIXME: re-implement «tolerance» parameter by $fl_tolerance special
      // variable
      // assert(tolerance!=undef);
      fl_bb_add($this_bbox/* +tolerance*[[-1,-1,-1],[1,1,1]] */);
    }
}

