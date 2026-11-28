/*!
 * Miscellaneous utilities.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <../../ext/NopSCADlib/lib.scad>
include <3d-engine.scad>

//! use children() for making a rail
module fl_rail(
  //! when undef or 0 rail degenerates into children(0)
  length
) {
  len = length ? length : 0;
  rotate(-90,FL_X)
    linear_extrude(height = len, center = true)
      projection()
        rotate(90,FL_X)
          children();
  for(i=[-1,1])
    translate(i*fl_Y(len/2))
      children();
}

/*!
 * cutout implementation.
 *
 * **TODO**: the interface is ugly, a different implementation based on
 * fl_direction_extrude() is available (see fl_new_cutout()).
 */
module fl_cutout(
  //! cutout length
  len,
  //! axis to use as Z (detects the cutout plane on Z==0)
  z=Z,
  //! axis to use as X
  x=X,
  //! translation applied BEFORE projection() useful for trimming when cut=true
  trim=[0,0,0],
  //! when true only the cutout plane is used for section
  cut=false,
  //! echo of children() when true
  debug=false,
  //! specifies the distance of the new outline from the original outline
  delta=0
  ) {
  fl_planeAlign(Z,X,z,x)
    linear_extrude(len)
      offset(delta)
        projection(cut)
          fl_planeAlign(z,x,Z,X)
            translate(trim)
              children();
  if (debug) #translate(trim) children();
}

function fl_bend_sheet(type,value)    = fl_property(type,"bend/sheet",value);
function fl_bend_faceSet(type,value)  = fl_property(type,"bend/face set",value);

/*!
 * folding objects contain bending information.
 *
 * «faces» is used for mapping each surface sizings and calculating the total
 * size of the sheet.
 *
 * The folding object is then created with the overall sheet bounding box.
 *
 */
function fl_folding(
  /*
   * key/value list of face sizings:
   *
   * - key  : one of the six cartesian semi axes (+X=[1,0,0], -Z=[0,0,1])
   * - value: 3d size [x-size,y-size,z-size]
   *
   * Missing faces means 0-sized.
   *
   * Examples
   *
   * ```
   * face=[
   *  [-X, [28, 78, 0.5]],
   *  [+Z, [51, 78, 0.5]],
   *  [+Y, [51, 28, 0.5]],
   *  [-Y, [51,  9, 0.5]],
   * ]
   * ```
   */
  faces,
  material  = "silver"
) = let(
    fcs     = [
      fl_get(faces,-X,[0,0,0]),
      fl_get(faces,+Z,[0,0,0]),
      fl_get(faces,+X,[0,0,0]),
      fl_get(faces,-Z,[0,0,0]),
      fl_get(faces,+Y,[0,0,0]),
      fl_get(faces,-Y,[0,0,0]),
    ],

    flat_w  = fcs[0].x+fcs[1].x+fcs[2].x+fcs[3].x,
    flat_h  = fcs[5].y+fcs[1].y+fcs[4].y,
    flat_t  = fcs[0].z,
    flat_bb = [O,[flat_w,flat_h,flat_t]],

    bent_w  = max(fcs[1].x,fcs[3].x),
    bent_h  = max(fcs[0].y,fcs[1].y,fcs[2].y,fcs[3].y),
    bent_t  = max(fcs[0].x,fcs[2].x,fcs[4].y,fcs[5].y),
    bent_bb = [[0,fcs[5].y,-bent_t],[bent_w,fcs[5].y+bent_h,0]]
  ) [
    fl_bb_corners(value=bent_bb),
    fl_bend_sheet(value=[fl_bb_corners(value=flat_bb)]),
    fl_bend_faceSet(value=fcs),
    fl_material(value=material),
  ];

/*!
 * 3d surface bending on rectangular cuboid faces.
 *
 * Faces and points passed to children (see the Children context below):
 *
 * ```
 *
 *                        N           M
 *                         +=========+                  ✛ ⇐ upper corner
 *                         |         |                     (at sizing x,y)
 *                         |   [4]   |
 *                 D      C|   +Y    |F      H          L
 *                 +=======+=========+=======+==========+
 *                 |       |         |       |          |
 *                 |  [0]  |   [1]   |  [2]  |    [3]   |
 *                 |  -X   |   +Z    |  +X   |    -Z    |
 *                 +=======+=========+=======+==========+
 *                 A      B|         |E      G          I
 *                         |   [5]   |
 *                         |   -Y    |
 * lower corner ⇒ ✛       +=========+
 * (at origin)            O           P
 * ```
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name               | Context  | Description                                                    |
 * | ------------------ | -------- | -------------------------------------------------------------- |
 * | $bend_sheet        | Children | object containing the calculated bounding corners of the sheet |
 * | $bend_A .. $bend_P | Children | 3d values of the corresponding points in the above picture     |
 * | $bend_size         | Children | list of six surface sizings in the order shown in the picture  |
 * | $bend_fid          | Children | current face id                                                |
 *
 */
module fl_bend(
  //! supported verbs: FL_ADD, FL_ASSEMBLY, FL_BBOX, FL_DRILL, FL_FOOTPRINT, FL_LAYOUT
  verbs       = FL_ADD,
  //! bend type as constructed from function fl_folding()
  type,
  //! when true children 3d surface is not bent
  flat=false,
  //! when undef native positioning is used
  octant,
  //! desired direction [director,rotation], native direction when undef ([+X+Y+Z])
  direction,
  //! when undef native positioning is used
  octant
) {
  assert(type!=undef);

  sheet       = fl_bend_sheet(type);
  flat_bbox   = fl_bb_corners(sheet);
  fcs         = fl_bend_faceSet(type);
  bent_bbox   = fl_bb_corners(type);
  // this API has two modes of operation:
  //  - as a 3d object when bent (the default)
  //  - as a 2d object when unfolded (flat=true)
  // use the correct bounding box when calculating the position matrix
  bbox        = flat ? flat_bbox : bent_bbox;
  size        = bbox[1]-bbox[0];
  material    = fl_material(type);

  D = direction ? fl_direction(direction) : FL_I;
  M = fl_octant(octant,bbox=bbox);

  module do_add() {
    fl_color(material)
      do_bend()
        children();
  }

  module always(fid,translate) {
    face    = fcs[fid];
    // children context
    $bend_fid   = fid;
    $bend_sheet = sheet;
    $bend_size  = fcs;
    $bend_A     = [0,                         $bend_size[5].y,                0];
    $bend_B     = [$bend_size[0].x,           $bend_A.y,                      0];
    $bend_C     = [$bend_B.x,                 $bend_B.y+$bend_size[0].y,      0];
    $bend_D     = [$bend_A.x,                 $bend_C.y,                      0];
    $bend_E     = [$bend_B.x+$bend_size[1].x, $bend_B.y,                      0];
    $bend_F     = [$bend_E.x,                 $bend_C.y,                      0];
    $bend_G     = [$bend_E.x+$bend_size[2].x, $bend_E.y,                      0];
    $bend_H     = [$bend_G.x,                 $bend_F.y,                      0];
    $bend_I     = [$bend_G.x+$bend_size[3].x, $bend_G.y,                      0];
    $bend_L     = [$bend_I.x,                 $bend_H.y,                      0];
    $bend_M     = [$bend_F.x,                 $bend_F.y+$bend_size[4].y,      0];
    $bend_N     = [$bend_C.x,                 $bend_M.y,                      0];
    $bend_O     = [$bend_B.x,                 0,                              0];
    $bend_P     = [$bend_O.x+$bend_size[5].x, 0,                              0];
    // translate on -Z when NOT FLAT so the resulting volume is
    // coherent with the bent bounding box
    translate(+Z(flat?0:-flat_bbox[1].z))
    intersection() {
      fl_place(bbox=flat_bbox,octant=+X+Y+Z)
        children();
      translate(translate)
        fl_cube(size=face,octant=+X+Y+Z);
    }
  }

  module do_bend() {
    // -X
    let(id=0,f=fcs[id]) if (f.x && f.y)
      if (flat)
        always(id,translate=[0,fcs[5].y]) children();
      else
        translate([0,0,-f.x]) rotate(-90,Y) always(id,translate=[0,fcs[5].y]) children();

    // +Z
    let(id=1,f=fcs[id]) if (f.x && f.y)
      if (flat)
        always(id,translate=[fcs[0].x,fcs[5].y]) children();
      else
        translate([-fcs[0].x,0]) always(id,translate=[fcs[0].x,fcs[5].y]) children();

    // +X
    let(id=2,f=fcs[id]) if (f.x && f.y)
      if (flat)
        always(id,translate=[fcs[0].x+fcs[1].x,fcs[5].y]) children();
      else
        translate([fcs[1].x,0])
          rotate(90,Y)
            translate([-fcs[0].x-fcs[1].x,0])
              always(id,translate=[fcs[0].x+fcs[1].x,fcs[5].y]) children();

    // -Z
    let(id=3,f=fcs[id]) if (f.x && f.y)
      if (flat)
        always(id,translate=[fcs[0].x+fcs[1].x+fcs[2].x,fcs[5].y]) children();
      else
        translate([f.x,0,-max(fcs[0].x,fcs[2].x)])
          rotate(180,Y)
            translate([-fcs[0].x-fcs[1].x-fcs[2].x,0])
              always(id,translate=[fcs[0].x+fcs[1].x+fcs[2].x,fcs[5].y]) children();

    // +Y
    let(id=4,f=fcs[id]) if (f.x && f.y)
      if (flat)
        always(id,translate=[fcs[0].x,fcs[5].y+fcs[1].y]) children();
      else
        translate([-fcs[0].x,fcs[5].y+fcs[1].y])
            rotate(-90,X)
              translate([0,-fcs[5].y-fcs[1].y])
                always(id,translate=[fcs[0].x,fcs[5].y+fcs[1].y]) children();

    // -Y
    let(id=5,f=fcs[id]) if (f.x && f.y)
      if (flat)
        always(id,translate=[fcs[0].x,0]) children();
      else
        translate([-fcs[0].x,f.y,-f.y])
          rotate(90,X)
            always(id,translate=[fcs[0].x,0]) children();
    fl_trace("***END***");
  }

  fl_vloop(verbs,bbox,octant,direction) {
    if ($this_verb==FL_ADD)
      fl_modifier($this_modifier) do_add() children();

    else if ($this_verb==FL_BBOX)
      fl_modifier($this_modifier)
        fl_bb_add(bbox,auto=true);

    else
      fl_error(["unimplemented verb",$this_verb]);
  }

}
