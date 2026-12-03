/*!
 * Box artifact engine.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../artifacts/spacer.scad>
include <../vitamins/countersinks.scad>
include <../vitamins/knurl_nuts.scad>
include <../vitamins/screw.scad>

use <../artifacts/profiles-engine.scad>
use <../foundation/fillet.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>
use <../foundation/util.scad>

//! Box namespace
FL_NS_BOX = "box";

//! gap between upper and lower parts when $fl_clearance is undef
FL_BOX_CLEARANCE = 0.3;

//! sheet thickness
function fl_box_thick(type,value)       = fl_property(type,"box/sheet thickness",value);
//! fold internal radius (square if undef)
function fl_box_radius(type,value)      = fl_property(type,"box/radius",value);
//! boolean: fillets inserted where needed
function fl_box_fillet(type,value)      = fl_property(type,"box/fillet",value);
//! fastenings in [«knurl nut thread type»,«screw nominal size»] format
function fl_box_fastenings(type,value)  = fl_property(type,"box/fastenings",value);

/*!
 * Box constructor.
 *
 * The box size is defined by exactly one among «xsize», «isize» and
 * «pload». The resulting object bounding box is the external one, while its
 * payload is the space available for the content.
 *
 * The gap between upper and lower parts is not a property: it is read from
 * the $fl_clearance parameter context by fl_box{}. Since it affects either
 * the bounding box or the payload (depending on how the size is defined),
 * both are function literals evaluated when retrieved (see fl_bb_corners()
 * and fl_payload()): they must be read with the same $fl_clearance passed to
 * fl_box{}.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name           | Context   | Description                                                                  |
 * | -------------- | --------- | ---------------------------------------------------------------------------- |
 * | $fl_clearance  | Parameter | read when bounding box and payload are retrieved, not at construction time  |
 *
 * TODO: external function returning the resulting bounding box having the
 * payload as input (and vice versa?)
 */
function fl_Box(
  //! external dimensions
  xsize,
  //! internal dimensions
  isize,
  //! payload bounding box
  pload,
  //! sheet thickness
  thick,
  //! fold internal radius (square if undef)
  radius,
  //! when true fillets are inserted where needed
  fillet      = true,
  /*!
   * Specifications for the fastenings of the upper part to the lower in
   * [«knurl nut thread type»,«screw nominal size»] format with:
   *
   *   - «knurl nut thread type»: either "linear" or "spiral".
   *   - «screw nominal size»   : countersink screw nominal size
   */
  fastenings  = ["linear",3]
) = assert(thick)
    assert(len([for(v=[xsize,isize,pload]) if (!is_undef(v)) v])==1,"exactly one among «xsize», «isize» and «pload» is mandatory")
  let(
    knut      = fl_knut_select(thread=fastenings[0],nominal=fastenings[1],best=FL_KNUT_SHORTEST),
    spacer_x  = fl_bb_size(fl_Spacer(knut=knut)).x,
    // [delta,delta2] for a given clearance, with:
    // delta  = «external bounding box» - «payload bounding box»
    // delta2 = «external bounding box» - «internal bounding box»
    deltas    = function(clearance) let(T_real=thick+clearance) [
      [-[T_real,T_real,thick],+[T_real,T_real,T_real+spacer_x]],
      [-[T_real,T_real,thick],+[T_real,T_real,T_real]]
    ],
    // «external bounding box» from the current $fl_clearance
    bbox      = function() let(
        d     = deltas(fl_clearance(default=FL_BOX_CLEARANCE)),
        size  = xsize ? xsize
              : isize ? isize+d[1][1]-d[1][0]
              : pload[1]-pload[0]+d[0][1]-d[0][0]
      ) pload ? pload+d[0] : [-size/2,+size/2]
  ) fl_Object(
    bbox            = function(type,key,value) bbox(),
    // «payload bounding box» = «external bounding box» - delta
    pload           = function(type,key,value) bbox()-deltas(fl_clearance(default=FL_BOX_CLEARANCE))[0],
    name            = "box",
    engine          = FL_NS_BOX,
    supported_verbs = [FL_ADD,FL_ASSEMBLY,FL_BBOX,FL_LAYOUT,FL_MOUNT,FL_PAYLOAD],
    others          = [
      fl_box_thick(value=thick),
      fl_box_radius(value=radius),
      fl_box_fillet(value=fillet),
      fl_box_fastenings(value=fastenings),
    ]
  );

/*!
 * Box engine.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name           | Context   | Description                                                          |
 * | -------------- | --------- | -------------------------------------------------------------------- |
 * | $FL_MOUNT      | Root      | FL_MOUNT attribute                                                   |
 * | $fl_clearance  | Parameter | gap between upper and lower parts (default FL_BOX_CLEARANCE)         |
 * | $box_materials | Children  | FL_LAYOUT list of used materials [«material_lower»,«material_upper»] |
 * |                | Children  | see fl_vmanage{} Children context                                    |
 */
module fl_box(
  //! supported verbs: see fl_supportedVerbs(), plus FL_AXES
  verbs           = FL_ADD,
  //! box object built by fl_Box()
  this,
  //! "all","upper","lower"
  parts           = "all",
  //! upper side color
  material_upper,
  //! lower side color
  material_lower,
  //! payload octant for content positioning
  lay_octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
) {
  assert(fl_engine(this)==FL_NS_BOX,"«this» must be a box built by fl_Box()");

  thick       = fl_box_thick(this);
  radius      = fl_box_radius(this);
  clearance   = fl_clearance(default=FL_BOX_CLEARANCE);
  fillet      = fl_box_fillet(this);
  fastenings  = fl_box_fastenings(this);
  bbox        = fl_bb_corners(this);
  pload       = fl_payload(this);
  size        = bbox[1]-bbox[0];

  scr_nominal = fastenings[1];
  knut        = fl_knut_select(thread=fastenings[0],nominal=scr_nominal,best=FL_KNUT_SHORTEST);
  spacer      = fl_Spacer(knut=knut);
  // first countersink screw matching nominal ⌀
  screw       = let(inventory=fl_ScrewInv(nominal=scr_nominal, head_type=hs_cs_cap, shorter_than=fl_thick(spacer))) assert(inventory) inventory[0];
  cs          = let(inventory=fl_cs_select(nominal=scr_nominal)) assert(inventory) inventory[0];

  T_real      = thick + clearance;
  sz_low      = size;
  sz_up       = [size.x,size.y-2*T_real,size.z-T_real];

  Mfront_knut = T([size.x/2,thick+clearance,sz_up.z+clearance]);
  Mback_knut  = T([size.x/2,size.y-thick-clearance,sz_up.z+clearance]);

  module back_spacer(verbs=FL_ADD,direction=[+Y,0])
    fl_spacer(verbs,spacer,anchor=[-Y],fillet=fillet?T_real/2:undef,$fl_thickness=[[0,0],[0,0],[0,T_real]],octant=+Y-Z,direction=direction,$fl_filament=undef)
      children();

  module front_spacer(verbs=FL_ADD)
    back_spacer(verbs, direction=[-Y,180])
      children();

  // countersink at its functional depth, its section exceeding the face by
  // $FL_EPSILON (see [Coplanar faces and $FL_EPSILON](../../foundation/epsilon.md))
  module countersink() {
    fl_countersink(type=cs);
    fl_new_cutout(fl_bb_corners(cs),+Z,$fl_thickness=$FL_EPSILON,$fl_tolerance=0)
      fl_countersink(type=cs);
  }

  module context() {
    $box_materials  = [material_lower,material_upper];
    children();
  }

  module lower() {
    corners = let(r=radius?radius+thick:0)[r,r,0,0];
      difference() {
        union() {
          for(i=[0,+1]) {
            translate(i*Y(size.y-thick))
              rotate(90,X)
                translate(-Z(thick))
                  linear_extrude(thick)
                    fl_square(quadrant=+X+Y,size=[size.x,size.z],corners=corners);
            if (fillet) let(h=sz_low.x-2*T_real)
              translate(i*Y(size.y-2*thick))
                translate([T_real,thick,thick])
                  fl_fillet([FL_ADD],r=thick,h=h,direction=[+X,90+i*90]);
          }
          fl_cube(size=[size.x,size.y,thick],octant=O0);
        }
        multmatrix(Mback_knut)
          back_spacer([FL_DRILL,FL_LAYOUT],$FL_LAYOUT="ON")
            translate($spc_director*$spc_thick)
              countersink();
        multmatrix(Mfront_knut)
          front_spacer([FL_DRILL,FL_LAYOUT],$FL_LAYOUT="ON")
            translate($spc_director*$spc_thick)
              countersink();
      }
  }

  module upper() {
    translate([0,T_real,T_real])
      fl_bentPlate(FL_ADD,type="U",size=[sz_up.x,sz_up.z,sz_up.y],thick=thick,radius=radius,octant=+X-Y+Z,direction=[+Y,0]/* ,material=material_upper */);
      multmatrix(Mback_knut)
        back_spacer();
      multmatrix(Mfront_knut) {
        front_spacer();
      }
  }

  module do_assembly() {
    translate(bbox[0]) {
      if (parts=="all" || parts=="upper") {
        multmatrix(Mback_knut)
          back_spacer(FL_ASSEMBLY);
        multmatrix(Mfront_knut)
          front_spacer(FL_ASSEMBLY);
      }
    }
  }

  /**
   * the followed approach is now to draw parts always in the first octant then move to bounding box
   */
  module do_add() {
    translate(bbox[0]) {
      if (parts=="all" || parts==("upper")) fl_color(material_upper) upper();
      if (parts=="all" || parts==("lower")) fl_color(material_lower) lower();
    }
  }

  module do_mount() {
    translate(bbox[0]) {
      if (parts=="all" || parts=="lower") {
        multmatrix(Mback_knut)
          back_spacer(FL_MOUNT)
            fl_screw(FL_DRAW,screw,$fl_thickness=$spc_thickness,$FL_ADD=$FL_MOUNT,$FL_ASSEMBLY=$FL_MOUNT);
        multmatrix(Mfront_knut)
          front_spacer(FL_MOUNT)
            fl_screw(FL_DRAW,screw,$fl_thickness=$spc_thickness,$FL_ADD=$FL_MOUNT,$FL_ASSEMBLY=$FL_MOUNT);
      }
    }
  }

  module do_layout()
    context()
      if (lay_octant)
        let(half_sz = (pload[1]-pload[0])/2)
          translate(pload[0]+half_sz+[lay_octant.x*half_sz.x,lay_octant.y*half_sz.y,lay_octant.z*half_sz.z])
            children();
      else
        children();

  module engine()
    if ($this_verb==FL_ADD)
      do_add();
    else if ($this_verb==FL_ASSEMBLY)
      do_assembly();
    else if ($this_verb==FL_BBOX)
      fl_bb_add(corners=bbox,$FL_ADD=$FL_BBOX);
    else if ($this_verb==FL_LAYOUT)
      do_layout()
        children();
    else if ($this_verb==FL_MOUNT)
      do_mount();
    else if ($this_verb==FL_PAYLOAD)
      fl_bb_add(pload,$FL_ADD=$FL_PAYLOAD);

  fl_vmanage(verbs,this,octant=octant,direction=direction)
    engine()
      children();
}
