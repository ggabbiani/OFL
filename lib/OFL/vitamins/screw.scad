/*!
 * Screw implementation file for OpenSCAD Foundation Library.
 *
 * Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
include <../../ext/NopSCADlib/core.scad>

include <../foundation/unsafe_defs.scad>
include <../foundation/dimensions.scad>

use <../foundation/3d-engine.scad>
use <../foundation/bbox-engine.scad>
use <../foundation/hole-engine.scad>
use <../foundation/mngm-engine.scad>
use <../foundation/type-engine.scad>

//! screw namespace
FL_SCREW_NS  = "screw";

// **** properties ************************************************************

//! Screw shaft length (i.e. the length of the screw without the head)
function fl_screw_shaft(type,value)         = fl_property(type,str(FL_SCREW_NS,"/shaft length"),value);

//! screw specifications in NopSCADlib format
// function fl_screw_specs(type,value,default) = fl_optProperty(type,"screw specifications",value,default);
function fl_screw_specs(type,value,default,mandatory=false) = fl_new_property(type,"screw specifications",value,default,mandatory);

// **** getters ***************************************************************

//! Returns the head style (hs_cap, hs_pan, hs_cs, hs_hex, hs_grub, hs_cs_cap or hs_dome)
function fl_screw_headType(type)  = screw_head_type(fl_screw_specs(type,mandatory=true));
//! Returns the head radius
function fl_screw_headR(type)     = screw_head_radius(fl_screw_specs(type,mandatory=true));
//! Returns the head ⌀
function fl_screw_headD(type)     = 2*screw_head_radius(fl_screw_specs(type,mandatory=true));
//! Returns the head height
function fl_screw_headH(type)     = screw_head_height(fl_screw_specs(type,mandatory=true));
//! Returns the default nut
function fl_screw_nut(type)       = screw_nut(fl_screw_specs(type,mandatory=true));
/*!
 * Screw counter sink height (i.e. how far a counter sink head will go into a
 * straight hole ⌀ «d»). More concretely its an alias of the nopscadlib
 * function screw_head_depth().
*/
function fl_screw_csh(type, hole_d=0) = screw_head_depth(fl_screw_specs(type,mandatory=true),hole_d);

/*!
 * Returns the hole ⌀ used during "clearance" FL_DRILL according to the
 * following formula:
 *
 *     hole ⌀ = nominal ⌀ + 2 * $fl_clearance
 *
 * The nominal ⌀ is the screw shaft ⌀ (i.e. the diameter of the screw without
 * the head).
 *
 * The $fl_clearance parameter is used to add a clearance to the hole ⌀. This
 * is useful when the screw is not a perfect fit in the hole.
 *
 * **NOTE:** when $fl_clearance is undef, the NopSCADlib clearance is used for
 * the hole ⌀ calculation.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                  |
 * | ------------- | --------- | ---------------------------- |
 * | $fl_clearance | Parameter | See also fl_canonicalClearance() |
 */
function fl_screw_clearanceD(type) = let(
  clearance = fl_canonicalClearance()
) is_undef(clearance) ?
    2*screw_clearance_radius(fl_screw_specs(type,mandatory=true)) :
    fl_nominal(type)+clearance*2;
//! Screw thread ⌀
function fl_screw_threadD(type)    = screw_thread_diameter(fl_screw_specs(type,mandatory=true));
//! Max screw thread length
function fl_screw_threadMax(type)  = screw_max_thread(fl_screw_specs(type,mandatory=true));

// **** helpers ***************************************************************

//! How far a counter sink head will go into a straight hole ⌀ «d»
function fl_screw_headDepth(type, d=0) = screw_head_depth(fl_screw_specs(type,mandatory=true),d);

/*!
 * Screw **specifications** inventory in NopSCADlib format.
 */
FL_SCREW_SPECS_INV = [for(list = screw_lists, screw=list) if (screw) screw];

/*!
 * Screw assembly stack.
 *
 * The screw assembly stack is a stack of accessory elements mounted on a screw
 * when finally assembled. This type represents a 'generic' not exhaustive
 * logic considering the following elements in a top-down order:
 *
 * - screw head
 * - optional head spring or star washer
 * - optional head washer
 * - optional material thickness
 * - optional nut washer
 * - optional nut spring or star washer
 * - optional nut
 *
 * The returned list includes all the thicknesses that contribute to determining
 * the minimum necessary screw shank length:
 *
 * 0. exact length of the shank resulting from the sum of the thicknesses of
 *    each element of the stack
 * 1. nearest standard screw length ≥ to the previous one
 * 2. head spring or star washer thickness (0 if not present)
 * 3. head washer thickness (0 if not present)
 * 4. material thickness as passed to the function (0 if not present)
 * 5. optional nut washer thickness (0 if not present)
 * 6. optional nut spring or star washer thickness (0 if not present)
 * 7. optional nut thickness (0 if not present)
 *
 * The assembly stack can be built in two ways:
 *
 * - without a prefixed length («shank» parameter set to 0 or undef)
 * - with a prefixed shank («shank» parameter ≠ 0)
 *
 * Below an example of a full assembly stack:
 *
 * ![full screw assembly stack](400x800/fig_SCREW_ASSEMBLED.png)
 */
function fl_screw_AssemblyStack(
  //! NopSCADlib screw type
  type,
  //! screw length, when undef or 0 the length is calculated programmatically
  shaft,
  //! undef, "spring" or "star"
  head_spring,
  //! undef, "default" or "penny"
  head_washer,
  //! material thickness
  thickness,
  //! undef, "default" or "penny"
  nut_washer,
  //! undef, "spring" or "star"
  nut_spring,
  //! undef, "default" or "nyloc"
  nut,
) =
  assert(type && !fl_native(type))
  assert(shaft==0 || is_undef(shaft) || is_num(shaft),shaft)
let(
  // nut_nyloc     = nut=="nyloc",
  screw_nut     = screw_nut(type),
  screw_washer  = screw_washer(type),
  thick_washer  = function(washer)
    is_undef(washer)              ? 0 :
    washer=="default"             ? washer_thickness(screw_washer) :
    assert(washer=="penny",washer)  washer_thickness(penny_washer(screw_washer)) ,
  thick_spring  = function(spring)
    is_undef(spring)            ? 0 :
    spring=="spring"            ? spring_washer_thickness(screw_washer) :
    assert(spring=="star",spring) washer_thickness(screw_washer), // missing star_washer_thickness()?!

  head_spring_t = head_spring ? thick_spring(head_spring) : 0,
  head_washer_t = head_washer ? thick_washer(head_washer) : 0,
  thickness     = thickness ? thickness : 0,
  nut_washer_t  = nut_washer ? thick_washer(nut_washer) : 0,
  nut_spring_t  = nut_spring ? thick_spring(nut_spring) : 0,
  nut_thick     = is_undef(nut) ? 0 : assert((nut=="default" || nut=="nyloc") && !is_undef(screw_nut) && screw_nut,fl_error(["No nut \"",nut,"\" found for screw \"",type[0],"\""])) nut_thickness(screw_nut, nut=="nyloc"),
  thick_all     = shaft ? shaft : thickness + head_spring_t + head_washer_t + nut_washer_t + nut_spring_t + nut_thick
)
[thick_all,screw_longer_than(thick_all),head_spring_t,head_washer_t,thickness,nut_washer_t,nut_spring_t,nut_thick];

/*!
 * Screw constructor: build a screw object from specifications and length.
 *
 * The shaft length is, in order of precedence: «length», the longest
 * commercial length not exceeding «shorter_than», the shortest commercial
 * length not below «longer_than» or, when none of them is passed, the
 * shortest commercial length covering the whole assembly stack (material
 * «thickness», washers, springs and nut, see fl_screw_AssemblyStack()).
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                                      |
 * | ------------- | --------- | ---------------------------------------------------------------- |
 * | $fl_clearance | Parameter | read when the clearance ⌀ property is fetched, not at construction time (see fl_screw_clearanceD()) |
 */
function fl_Screw(
  //! NopSCADlib screw specifications
  nop,
  //! Shaft length
  length,
  //! Shaft length longer or equal than «longer_than»
  longer_than,
  //! Shaft length shorter or equal than «shorter_than»
  shorter_than,
  //! undef, "spring" or "star"
  head_spring,
  //! undef, "default" or "penny"
  head_washer,
  //! material thickness
  thickness,
  //! undef, "default" or "penny"
  nut_washer,
  //! undef, "spring" or "star"
  nut_spring,
  //! undef, "default" or "nyloc"
  nut
) =
  assert(nop)
  let(
    // Constructor should not leverage on $fl_thickness (nor any runtime
    // context variable) to determine the length of the screw.
    lens    = let(
      length  = length ? length
              : is_num(shorter_than) ? screw_shorter_than(shorter_than)
              : is_num(longer_than) ? screw_longer_than(longer_than)
              // shortest commercial length covering the whole assembly stack
              : fl_screw_AssemblyStack(nop, undef, head_spring, head_washer, thickness, nut_washer, nut_spring, nut)[1]
    ) fl_screw_AssemblyStack(nop, length, head_spring, head_washer, thickness, nut_washer, nut_spring, nut),
    head_h  = screw_head_height(nop),
    bbox    = let(
      r         = max(screw_radius(nop),screw_head_radius(nop)),
      positive  = lens[2]+lens[3]
    ) [
      [-r,-r,-lens[0] + positive],
      [+r,+r,+head_h  + positive]
    ],
    nominal_d = 2*screw_radius(nop),
    props     = let(
      head_d        = 2*screw_head_radius(nop),
      clearance_d   = function(type,key,value)  let(c=fl_canonicalClearance()) is_undef(c) ? 2*screw_clearance_radius(nop) : nominal_d+c*2,
      thread_max    = screw_max_thread(nop),
      thickness     = function(type,key,value)  fl_thickness(-Z)
    ) [
      fl_screw_specs  (value  = nop       ),
      fl_screw_shaft  (value  = lens[0]   ),
      fl_preferredCutouts       (value  = [+Z]      ),
      fl_dimensions   (value  = fl_DimensionPack([
        fl_Dimension(lens[0],     "shaft"       ),
        fl_Dimension(head_h,      "head"        ),
        fl_Dimension(head_d,      "head d"      ),
        fl_Dimension(nominal_d,   "nominal d"   ),
        fl_Dimension(clearance_d, "clearance d" ),
        fl_Dimension(thickness,   "thickness"   ),
      ])),
    ]
  ) fl_Object(
    bbox,
    name            = nop[0],
    description     = nop[1],
    nominal         = nominal_d,
    // FL_ASSEMBLY (washers, springs and nut) is always supported since the
    // accessories are passed to fl_screw{} too: without them it is a no-op
    supported_verbs = [FL_ADD,FL_ASSEMBLY,FL_BBOX,FL_CUTOUT,FL_DRILL,FL_FOOTPRINT],
    others          = props
  );

function fl_opt_Screw(
  //! NopSCADlib screw specifications
  nop,
  //! Shaft length
  length,
  //! Shaft length longer or equal than «longer_than»
  longer_than,
  //! Shaft length shorter or equal than «shorter_than»
  shorter_than,
  //! undef, "spring" or "star"
  head_spring,
  //! undef, "default" or "penny"
  head_washer,
  //! material thickness
  thickness,
  //! undef, "default" or "penny"
  nut_washer,
  //! undef, "spring" or "star"
  nut_spring,
  //! undef, "default" or "nyloc"
  nut
) = nop ?
  fl_Screw(nop,length,longer_than,shorter_than,head_spring,head_washer,thickness,nut_washer,nut_spring,nut) :
  undef;

/*!
 * Builds a screw object inventory from specifications selection and shaft length.
 */
function fl_ScrewInv(
  //! mandatory search inventory
  specs=FL_SCREW_SPECS_INV,
  //! screw name, ignored when undef
  name,
  //! nominal ⌀, when 0 or undef is ignored
  nominal,
  /*!
   * Either a scalar or a list with each element equal to one of the following:
   *
   * - hs_cap
   * - hs_pan
   * - hs_cs
   * - hs_hex
   * - hs_grub
   * - hs_cs_cap
   * - hs_dome
   */
  head_type,
  /*!
   * head name is one of the following:
   *
   * - "cap"
   * - "pan"
   * - "cs"
   * - "hex"
   * - "grub"
   * - "cs_cap"
   * - "dome"
   */
  head_name,
  //! Shaft exact length
  length,
  //! Shaft length longer or equal to «longer_than»
  longer_than,
  //! Shaft length shorter or equal to «shorter_than»
  shorter_than,
  //! undef, "spring" or "star"
  head_spring,
  //! undef, "default" or "penny"
  head_washer,
  //! material thickness
  thickness,
  //! undef, "default" or "penny"
  nut_washer,
  //! undef, "spring" or "star"
  nut_spring,
  //! undef, "default" or "nyloc"
  nut,
) = let(
  head_spring_l = is_undef(head_spring) ? [] : is_list(head_spring) ? head_spring : [head_spring],
  head_washer_l = is_undef(head_washer) ? [] : is_list(head_washer) ? head_washer : [head_washer],
  nut_washer_l  = is_undef(nut_washer)  ? [] : is_list(nut_washer)  ? nut_washer  : [nut_washer],
  nut_spring_l  = is_undef(nut_spring)  ? [] : is_list(nut_spring)  ? nut_spring  : [nut_spring],
  washer_l      = fl_list_unique(concat(head_spring_l,head_washer_l,nut_washer_l,nut_spring_l))
) fl_Inventory([
  for(nop=fl_screw_specs_select(specs, name, nominal, head_type, head_name, nut, washer_l))
    fl_Screw(nop, length, longer_than, shorter_than, head_spring, head_washer, thickness=thickness, nut_washer=nut_washer, nut_spring=nut_spring, nut=nut)
]);

/*!
 * Return a list of screw **specifications** matching the passed properties from
 * «inventory».
 *
 * **NOTE:** when a parameter is undef the corresponding property is not
 * checked.
 */
function fl_screw_specs_select(
  //! mandatory search inventory
  inventory=FL_SCREW_SPECS_INV,
  //! screw name, ignored when undef
  name,
  //! nominal ⌀, in form `[operator,value]` (see fl_list_ValueFilter() for details)
  nominal,
  /*!
   * Either a scalar or a list with each element equal to one of the following:
   *
   *  - hs_cap
   *  - hs_pan
   *  - hs_cs
   *  - hs_hex
   *  - hs_grub
   *  - hs_cs_cap
   *  - hs_dome
   */
  head_type,
  /*!
   * head name is one of the following:
   *
   *  - "cap"
   *  - "pan"
   *  - "cs"
   *  - "hex"
   *  - "grub"
   *  - "cs_cap"
   *  - "dome"
   */
  head_name,
  /*!
   * nut support:
   *
   * - undef    : no nut required
   * - "default": default nut required
   * - "nyloc"  : nyloc nut required
   */
  nut,
  /*!
   * washer support, is either a scalar or a list with each element equal to one of:
   *
   * - "default": default washer required
   * - "penny"  : penny washer required
   * - "spring" : spring washer required
   * - "star"   : star washer required
   *
   * **NOTE:** if undef or [] no washer support required
   */
  washer
) = let(
    washer          = is_undef(washer) ? undef : is_list(washer) ? len(washer)==0 ? undef : washer : [washer],
    // verify if «screw» supports «washer_type» (one of "default", "spring", "star" or "penny")
    chk_washer_list = function(screw,list) let(
      w           = screw_washer(screw),
      chk_washer  = function(washer_type) (
        w && (
            washer_type=="default"  ||
            washer_type=="spring"   ||
            washer_type=="star"     ||
            (assert(washer_type=="penny",washer_type) penny_washer(w))
        )
      )
    ) list==[] ? true : chk_washer(list[0]) ? chk_washer_list(screw, fl_pop(list)) : false,
    head_type     =
      head_type ?
        assert(is_num(head_type)) head_type :
      head_name ?
        assert(is_string(head_name),head_name)
        fl_switch(head_name,[
          ["cap"    ,hs_cap     ],
          ["pan"    ,hs_pan     ],
          ["cs"     ,hs_cs      ],
          ["hex"    ,hs_hex     ],
          ["grub"   ,hs_grub    ],
          ["cs cap" ,hs_cs_cap  ],
          ["dome"   ,hs_dome    ]
        ]) :
      undef,
  filters = [
    if (!is_undef(name))      fl_list_ValueFilter(function(screw,default) screw[0],               select=name),
    if (!is_undef(nominal))   fl_list_ValueFilter(function(screw,default) 2*screw_radius(screw),  select=nominal),
    if (!is_undef(head_type)) fl_list_ValueFilter(function(screw,default) screw_head_type(screw), select=head_type),
    if (!is_undef(washer))    function(screw) chk_washer_list(screw,washer),
    if (!is_undef(nut))       function(screw) (((nut=="default" || nut=="nyloc") && screw_nut(screw)))
  ],
  result = assert(inventory) fl_list_filter(inventory, filters)
) result;

/*!
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                                            |
 * | ------------- | --------- | ---------------------------------------------------------------------- |
 * | $fl_clearance | Parameter | used during FL_DRILL. See also fl_canonicalClearance()                     |
 * | $fl_thickness | Parameter | thickness during FL_ASSEMBLY and FL_CUTOUT. See also fl_canonicalThickness() |
 * | $fl_tolerance | Parameter | used during FL_FOOTPRINT. See also fl_canonicalTolerance()                 |
 * | $FL_BBOX      | Root      | FL_BBOX attribute                                                      |
 * | $FL_DRILL     | Root      | FL_DRILL attribute                                                     |
 */
module fl_screw(
  //! supported verbs: see fl_supportedVerbs(), plus FL_AXES
  verbs       = FL_ADD,
  //! OFL screw type
  type,
  //! undef, "spring" or "star"
  head_spring,
  //! undef, "default", "penny" or "nylon"
  head_washer,
  //! undef, "default", "penny" or "nylon"
  nut_washer,
  //! undef, "spring" or "star"
  nut_spring,
  //! undef, "default" or "nyloc"
  nut,
  //! drill type: "clearance" or "tap"
  dri_type  = "clearance",
  /*!
   * FL_CUTOUT direction list, if undef then the preferred cutout direction
   * attribute is used.
   */
  cut_dirs,
  //! translation applied to cutout
  cut_drift=0,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant,
) {
  nop           = assert(type) assert(fl_native(type),type) fl_screw_specs(type);
  screw_nut     = screw_nut(nop);
  screw_washer  = screw_washer(nop);
  shaft         = fl_screw_shaft(type);
  lens          = fl_screw_AssemblyStack(
    type        = nop,
    shaft       = shaft,
    head_spring = head_spring,
    head_washer = head_washer,
    thickness   = fl_thickness(-Z),
    nut_washer  = nut_washer,
    nut_spring  = nut_spring,
    nut         = nut);
  head_h        = fl_screw_headH(type);
  head_spring_t = lens[2];
  head_washer_t = lens[3];
  nut_washer_t  = lens[5];
  nut_spring_t  = lens[6];
  nut_t         = lens[7];
  clearance_d   = fl_screw_clearanceD(type);
  nominal_d     = fl_nominal(type);
  hole_r        = dri_type=="clearance" ? clearance_d/2 : nominal_d/2;
  dims          = fl_dimensions(type);
  Z_delta       = head_washer_t+head_spring_t;
  supported_co  = fl_preferredCutouts(type);
  cut_dirs      = cut_dirs ? cut_dirs : supported_co;

  module do_assembly() {

    module my_washer(w_type)
      if (w_type=="default") washer(screw_washer);
      else if (w_type=="nylon") fl_color("DarkSlateGray") washer(screw_washer);
      else penny_washer(screw_washer);

    // positive Z
    if (head_washer)
      my_washer(w_type = head_washer);
    translate(+Z(head_washer_t))
      if (head_spring)
        if (head_spring=="spring") spring_washer(screw_washer); else star_washer(screw_washer);

    // negative Z below thickness
    translate(-Z(fl_thickness(-Z))) {
      if (nut_washer)
        rotate(180,X)
          my_washer(w_type = nut_washer);
      translate(-Z(nut_washer_t)) {
        if (nut_spring)
          rotate(180,X)
            if (nut_spring=="spring") spring_washer(screw_washer); else star_washer(screw_washer);

        translate(-Z(nut_spring_t))
          if (nut)
            assert(!is_undef(screw_nut)&&screw_nut!=false,fl_error(["No nut \"",nut,"\" found for screw \"",nop[0],"\""]))
            rotate(180,X)
              nut(screw_nut, nyloc=(nut=="nyloc"), brass = false, nylon = false);
      }
    }
  }

  module do_footprint() {
    centroid = fl_centroid($this_bbox);
    translate(Z(Z_delta))
      resize($this_size+2*fl_tolerance()*[1,1,1])
        rotate(180,Y)
          rotate_extrude()
            intersection() {
              projection()
                fl_direct(direction=[-Y,0])
                  screw(nop,shaft);
              let(h=screw_head_height(nop))
                translate([0,-h])
                  let(w=let(r=screw_head_radius(nop)) r?r:screw_radius(nop))
                    square(size=[w,shaft+h]);
            }
  }

  module dimensionLines() {
    $dim_width  = 0.1;
    $dim_object = type;
    // right view
    let(
      shaft       = fl_property(dims,"shaft"),
      head        = fl_property(dims,"head"),
      clearance   = fl_property(dims,"clearance d"),
      nominal     = fl_property(dims,"nominal d"),
      head_d      = fl_property(dims,"head d"),
      thickness   = fl_property(dims,"thickness"),
      $dim_view   = "right"
    ) {
      fl_dimension(geometry=thickness,align="negative",distr="h+");

      translate(+Z(Z_delta)) {
        fl_dimension(geometry=shaft,align="negative",distr="h+",$dim_level=+1);
        fl_dimension(geometry=head,align="positive",distr="h+",$dim_level=1);


      }
      fl_dimension(geometry=head_d,distr="v+");
      fl_dimension(geometry=nominal,distr="v-")
        fl_dimension(geometry=clearance,distr="v-");
    }
  }

  fl_vmanage(verbs,type,octant,direction) {
    if ($this_verb==FL_ADD) {
      translate(Z(Z_delta))
        screw(nop, shaft);
        // screw_and_washer(nop, shaft, star =true, penny =true);

      if (fl_dbg_dimensions())
        dimensionLines();

    } else if ($this_verb==FL_BBOX) {
      fl_bb_add($this_bbox,$FL_ADD=$FL_BBOX);

    } else if ($this_verb==FL_ASSEMBLY) {
      do_assembly();

    } else if ($this_verb==FL_CUTOUT) {
      fl_cutoutLoop(cut_dirs, fl_preferredCutouts($this))
        if ($co_preferred) {
          fl_new_cutout($this_bbox,$co_current,
            drift         = cut_drift-head_h,
            $fl_thickness = fl_thickness($co_current)+head_h
          )
            do_footprint();
        }

    } else if ($this_verb==FL_DRILL) {
      // exceeds by $FL_EPSILON only the entry face: callers drilling
      // pass-through holes must provide a longer screw (see fl_screw_holes{})
      translate(Z(Z_delta+$FL_EPSILON))
        fl_cylinder(FL_ADD,h=shaft+$FL_EPSILON,r=hole_r,octant=-Z,$FL_ADD=$FL_DRILL);

    } else if ($this_verb==FL_FOOTPRINT) {
      do_footprint();
    }
  }
}

/*!
 * Screw driven hole execution. The main difference between this module and
 * fl_lay_holes{} is that the FL_DRILL verb is delegated to screws.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                                     |
 * | ------------- | --------- | --------------------------------------------------------------- |
 * | $fl_thickness | Parameter | added to the hole depth along the drilling direction (i.e. -$hole_n), either a scalar or a full semi-axis value list (see fl_canonicalThickness()) |
 * | $fl_tolerance | Parameter | tolerance applied to screw countersink and length (see fl_canonicalTolerance()) |
 *
 * **NOTE:** supported normals are x,y or z semi-axis ONLY
 *
 */
module fl_screw_holes(
  //! list of hole specs
  holes,
  //! enabled normals in floating semi-axis list form
  enable  = [-X,+X,-Y,+Y,-Z,+Z],
  //! pass-through hole depth
  depth=0,
  //! fallback NopSCADlib screw specs
  nop_screw,
  //! drill type ("clearance" or "tap")
  type="clearance",
  countersunk=false
) {
  $fl_thickness = fl_canonicalThickness();
  tolerance     = fl_tolerance();
  fl_lay_holes(holes,enable,depth) let(
    nop     = $hole_screw ?  $hole_screw : nop_screw,
    len     = ($hole_depth ? $hole_depth : depth)+fl_thickness(-$hole_n),
    // pass-through: tolerance and $FL_EPSILON exceeding the exit face
    screw   = fl_Screw(nop,len+tolerance+$FL_EPSILON)
  )  {
    fl_screw([FL_DRILL],screw,dri_type=type,$FL_DRILL="ON");
    if (countersunk) let(
      head_d  = fl_screw_headD(screw)
    ) resize((head_d+2*tolerance)*[1,1,0],auto=true)
        screw_countersink(nop);
  }
}

/*!
 * Screw version of fl_rail{}.
 *
 * Differently from fl_rail{} this module automatically take care of the screw
 * geometry for the creation of a proper rail.
 *
 * ![rail example](256x256/fig_DOME_SCREW_EXAMPLE.png)
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                               |
 * | ------------- | --------- | --------------------------------------------------------- |
 * | $fl_clearance | Parameter | defines the track clearance. See also fl_canonicalClearance() |
 * | $fl_thickness | Parameter | used for screw FL_CUTOUT. See also fl_canonicalThickness()    |
 */
module fl_screw_rail(
  //! when undef or 0 rail degenerates into children()
  length,
  //! OFL screw used for the rail
  screw
) {

  module proxy()
    fl_screw([FL_FOOTPRINT,FL_CUTOUT],screw,$fl_tolerance=fl_clearance());

  // the default value of .01 is a workaround for the rounding error of the
  // resulting screw head in case of dome screws.
  $fl_thickness = fl_canonicalThickness(0.01);
  // central part of the track
  translate(-Y(length/2))
    fl_direction_extrude(direction=[+Y,0], length=length)
      proxy();
  // ends of the track
  for(t=[-Y(length/2),+Y(length/2)])
    translate(t)
      proxy();
}
