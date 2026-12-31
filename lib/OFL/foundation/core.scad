/*!
 * Base definitions for OpenSCAD.
 *
 * Each module and function documents its runtime contexts providing a similar
 * table (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name    | Context   | Description                              |
 * | ------- | --------- | ---------------------------------------- |
 * | $fl_xxx | Parameter | «$fl_xxx» description following here ... |
 * | $ns_yyy | Children  | «$ns_yyy» description following here ... |
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

use <../../ext/scad-utils/spline.scad>
use <traits-engine.scad>

//**** language extension *****************************************************

module fl_extrude_if(condition, height, convexity)
  if (condition)
    linear_extrude(height,convexity=convexity)
      children();
  else
    children();

//! when «condition» is true children are render()ed, fast CSG is used otherwise
module fl_render_if(condition)
  if (condition)
    render()
      children();
  else
    children();

/*!
 * implementation of switch statement as a function: when «value» matches a case,
 * the corresponding value is returned, undef otherwise.
 *
 * example:
 *
 *     value  = 2.5;
 *     result = fl_switch(value,[
 *         [2,  3.2],
 *         [2.5,4.0],
 *         [3,  4.0],
 *         [5,  6.4],
 *         [6,  8.0],
 *         [8,  9.6]
 *       ]
 *     );
 *
 * result will be 4.0.
 *
 * 'case' list elements can be function literal like in the following example:
 *
 *     value  = 2.5;
 *     result = fl_switch(value,[
 *         [function(e) (e<0),  "negative"],
 *         [0,                  "null"    ],
 *         [function(e) (e>0),  "positive"]
 *       ]
 *     );
 *
 * result will be "positive".
 */
function fl_switch(
  //! the value to be checked
  value,
  //! a list with each item composed by a couple «expression result»/«value»
  cases,
  //! value returned in case of no match or when «value» is undef
  otherwise
) = cases ?
      let(
        case    = assert(is_list(cases))  cases[0],
        label   = assert(is_list(case))   case[0],
        success = is_function(label) ? label(value) : value==label
      ) success ?
        case[1] :
        fl_switch(value,[for(i=[1:1:len(cases)-1]) cases[i]],otherwise) :
    otherwise;

//*****************************************************************************
// versioning

function fl_version() = [4,1,1];

function fl_versionNumber() = let(
  version = fl_version()
) version.x*10000+version.y*100+version.z;

//*****************************************************************************
// status

module fl_status() {
  v=fl_version();
  echo(str("**OFL** Version: ",v.x,".",v.y,".",v.z));
  if (fl_debug()) {
    // echo(str("**OFL** Debug                 : ",fl_debug()));
    echo(str("**OFL** Viewport translation  : ",$vpt));
    echo(str("**OFL** Viewport rotation     : ",$vpr));
    echo(str("**OFL** Camera distance       : ",$vpd));
    let(
      v = concat($vpt,$vpr,[$vpd])
    ) echo(str("**OFL** camera parameters  : ",v[0],",",v[1],",",v[2],",",v[3],",",v[4],",",v[5],",",v[6]));
  }
}

//*****************************************************************************
// assertions

//! compose an error message
function fl_error(
  //! string or vector of strings
  message
) = fl_strcat(concat(["***OFL ERROR***:"],is_list(message) ? message : [message])," ");

//! force an error if condition is false or undef
module fl_error(
  //! string or vector of strings
  message,
  //! error if false or undef
  condition,
) assert(condition,fl_error(message));

//**** base transformations ***************************************************

//! transforms 3D to 2D coords by clipping Z plane
function fl_2(v) = assert(len(v)>1) [v.x,v.y];

//! transforms homogeneous to 3D coords
function fl_3(v)  = assert(len(v)>2) len(v)==3 ? v : [v.x,v.y,v.z] / v[3];

//! transforms 3D coords to homogeneous
function fl_4(v)  = assert(len(v)>2) len(v)==3 ? [v.x,v.y,v.z,1] : v / v[3];

/*!
 * Returns M * v , actually transforming v by M.
 *
 * **NOTE:** result in 3d format
 */
function fl_transform(
  //! 4x4 transformation matrix
  M,
  //! fl_vector (in homogeneous or 3d format)
  v
) =
  assert(len(M)==4 && len(M[0])==4, M)
  assert(is_list(v) && len(v)>2,    v)
  fl_3(M * fl_4(v));

//**** CAD control ************************************************************

/*!
 * Returns the rotation list corresponding to an OpenSCAD projection view.
 *
 * Example setting OpenSCAD projection programmatically by changing the variable
 * $vpn value to the "top" view:
 *
 *     $vpr = fl_view("top");
 *
 */
function fl_view(
  /*!
   * one of the following esoteric names:
   *
   * - "right"
   * - "top"
   * - "bottom"
   * - "left"
   * - "front"
   * - "back"
   */
  name
) =
  fl_switch(name,[["right",[90,0,90]],["top",O],["bottom",[180,0,0]],["left",[90,0,270]],["front",[90,0,0]],["back",[90,0,180]]],$vpr);

/*!
 * returns the esoteric name associated to the current OpenSCAD view:
 *
 * | Returned string  | Projection plane  |
 * | ---------------- | ----------------- |
 * | "right"          | YZ                |
 * | "top"            | XY                |
 * | "bottom"         | YX                |
 * | "left"           | ZY                |
 * | "front"          | XZ                |
 * | "back"           | ZX                |
 * | "other"          | -                 |
 */
function fl_currentView() =
  fl_switch($vpr,[[[90,0,90],"right"],[O,"top"],[[180,0,0],"bottom"],[[90,0,270],"left"],[[90,0,0],"front"],[[90,0,180],"back"]],"other");


//*****************************************************************************
// OFL GLOBALS

/*!
 * Overlap introduced where two shapes would otherwise share coplanar faces
 * (ex. a hole subtracted from a solid of the same thickness), valid both in
 * preview and render.
 *
 * Boolean operations on exactly coplanar faces are mathematically well
 * defined, but floating point calculations can make them only nearly
 * coplanar, so that the result depends on the geometry engine (ex. Manifold
 * leaving a zero thickness membrane in place of a pass-through hole). The
 * same overlap removes the z-fighting during preview.
 *
 * The overlap must never alter the object geometry: subtracted shapes exceed
 * the solid only outside of it, added shapes compenetrate only inside. See
 * [Coplanar faces and $FL_EPSILON](../../foundation/epsilon.md) for the
 * complete rules and patterns.
 *
 * Root context global setting: 0.01 when undefined.
 */
$FL_EPSILON = is_undef($FL_EPSILON) ? 0.01 : $FL_EPSILON;

//! PER SURFACE distance in case of movable parts to be doubled when applied to a diameter
fl_MVgauge  = 0.6;

//! PER SURFACE distance in case of jointed parts to be doubled when applied to a diameter
fl_JNgauge  = fl_MVgauge/4;

//! Recommended tolerance for FDM as stated in [How do you design snap-fit joints for 3D printing?](https://www.3dhubs.com/knowledge-base/how-design-snap-fit-joints-3d-printing/)
fl_FDMtolerance = 0.5;

/*!
 * function literal converting from 2d to 3d by projection on plane Z==0
 *
 * NOTE: it's safe to be used as function literal parameter in fl_list_transform()
 */
FL_3D = function(p) [p.x,p.y,0];

/*!
 * function literal converting 3D to 2D coords by clipping Z plane
 *
 * NOTE: it's safe to be used as function literal parameter in fl_list_transform()
 */
FL_2D = function(p) fl_2(p);

//! X axis
FL_X = [1,0,0];
//! Y axis
FL_Y = [0,1,0];
//! Z axis
FL_Z = [0,0,1];
//! Origin
FL_O = [0,0,0];

//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping first octant
FL_O0 = [+1,+1,+1];
//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 1
FL_O1 = [-1,+1,+1];
//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 2
FL_O2 = [-1,-1,+1];
//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 3
FL_O3 = [+1,-1,+1];
//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 4
FL_O4 = [+1,-1,-1];
//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 5
FL_O5 = [-1,-1,-1];
//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 6
FL_O6 = [-1,+1,-1];
//! [Gray code](https://en.wikipedia.org/wiki/Gray_code) enumeration mapping octant 7
FL_O7 = [+1,+1,-1];

//! Roman enumeration of first quadrant
FL_QI   = [+1,+1,undef];
//! Roman enumeration of quadrant 2
FL_QII  = [-1,+1,undef];
//! Roman enumeration of quadrant 3
FL_QIII = [-1,-1,undef];
//! Roman enumeration of quadrant 4
FL_QIV  = [+1,-1,undef];

//! identity matrix in homogeneous coordinates
FL_I=[
  [1,0,0,0],
  [0,1,0,0],
  [0,0,1,0],
  [0,0,0,1],
];

//! translation matrix in homogeneous coordinates
function fl_T(
  /*!
   * depending on the passed value the actual translation matrix will be:
   *
   * - scalar ⇒ [t,t,t]
   * - 2d space vector⇒ [t.x,t.y,0]
   * - 3d space vector⇒ [t.x,t.y,t.z]
   */
  t
) = let(
  t = is_num(t) ? [t,t,t] : assert(is_list(t),t) len(t)==2 ? [t.x,t.y,0] : assert(len(t)>=3,t) [t.x,t.y,t.z]
) [
  [1,0,0, t.x ],
  [0,1,0, t.y ],
  [0,0,1, t.z ],
  [0,0,0, 1   ]
];

//! scale matrix in homogeneous coordinates
function fl_S(s) = is_list(s)
  ? [
      [s.x, 0,    0,    0 ],
      [0,   s.y,  0,    0 ],
      [0,   0,    s.z,  0 ],
      [0,   0,    0,    1 ]
    ]
  : fl_S([s,s,s]);

//! rotation around X matrix
function fl_Rx(theta) =
[
  [1,           0,            0,           0],
  [0,           cos(theta),   -sin(theta), 0],
  [0,           sin(theta),   cos(theta),  0],
  [0,           0,            0,           1]
];

//! rotation around Y matrix
function fl_Ry(theta) = [
  [cos(theta),  0,            sin(theta),  0],
  [0,           1,            0,           0],
  [-sin(theta), 0,            cos(theta),  0],
  [0,           0,            0,           1]
];

//! rotation around Z matrix
function fl_Rz(theta) = [
  [cos(theta),  -sin(theta),  0,  0],
  [sin(theta),  cos(theta),   0,  0],
  [0,           0,            1,  0],
  [0,           0,            0,  1]
];

//! composite rotation around X then Y then Z axis
function fl_Rxyz(angle) = fl_Rz(angle.z) * fl_Ry(angle.y) * fl_Rx(angle.x);

/*!
 * rotation matrix about arbitrary axis.
 *
 * TODO: check with more efficient alternative [here](https://gist.github.com/kevinmoran/b45980723e53edeb8a5a43c49f134724)
 */
function fl_R(
  //! arbitrary axis
  u,
  //! rotation angle around «u»
  theta
) =
  let(M = fl_align(u,FL_X))
  matrix_invert(M)  // align X to «u»
  * fl_Rx(theta)    // rotate «theta» about X
  * M;              // align «u» to X

//! Axis X * scalar «x». Generally used for X translation
function fl_X(x) = [x,0,0];
//! Axis Y * scalar «y». Generally used for Y translation
function fl_Y(y) = [0,y,0];
//! Axis Z * scalar «z». Generally used for Z translation
function fl_Z(z) = [0,0,z];

/*!
 * return true if «flag» is present in «list».
 * TODO: make a case insensitive option
 */
function fl_isSet(flag,list) = search([flag],list)!=[[]];

//**** verbs ******************************************************************

//! add a base shape (with no components nor screws)
FL_ADD        = "FL_ADD add base shape (no components nor screws)";
/*!
 * add predefined component shape(s).
 *
 * **NOTE:** this operation doesn't include screws, for these see variable FL_MOUNT
 */
FL_ASSEMBLY   = "FL_ASSEMBLY add predefined component shape(s)";
//! draws local reference axes
FL_AXES       = "FL_AXES draw of local reference axes";
//! adds a bounding box containing the object
FL_BBOX       = "FL_BBOX adds a bounding box containing the object";
/*!
 * Layout of predefined cutout shapes (±X,±Y,±Z).
 *
 * Cutouts are provided through extrusion of object sections along one or more
 * semi-axes (±X,±Y,±Z).
 *
 * **Supported directions**
 *
 * The supported cutout directions are specified via fl_preferredCutouts() property as a
 * list of directions along which the cutout occurs. Audio jacks for example
 * support cutout along +X axis, while DIN rails support cutout on -Z and +Z axes.
 *
 * When triggering the FL_CUTOUT verb without passing any direction
 * (`cut_dirs==undef`), cutout is done on **all** the supported directions. When
 * `cut_dirs==[]` instead, the FL_CUTOUT is a no-op. In all the other cases,
 * cutout is performed only on the directions that are specified in the cut_dirs
 * parameter AND that are supported (i.e. present as list element in the
 * fl_preferredCutouts() property).
 *
 * **NOTE:** The fl_preferredCutouts() property also modifies the behavior of the object
 * when it is passed as a component (via fl_Component()) of a 'parent' object.
 * In these cases, objects do not modify the bounding box of their parent along
 * the 'supported' directions.
 *
 * **Verb implementation**
 *
 * Inside a fl_vmanage{} loop, its typical usage is the following:
 *
 *     ...
 *     cut_dirs    = cut_dirs ? cut_dirs : fl_preferredCutouts(type);
 *     ...
 *     fl_vmanage(verbs,type,octant=octant,direction=direction)
 *       ...
 *       else if ($this_verb==FL_CUTOUT) {
 *         fl_cutoutLoop(cut_dirs, fl_preferredCutouts($this))
 *           if ($co_preferred) {
 *             // $co_current contain the current preferred cutout direction
 *             ...
 *           }
 *       }
 *       ...
 *
 * **Parameters**
 *
 * FL_CUTOUT behavior can be modified through the following parameters:
 *
 * | Name      | Default | Description |
 * | --------- | ------- | ----------- |
 * | cut_dirs  | preferred cutout directors as returned by fl_preferredCutouts() property | List of semi-axes for the desired cutout directions, cutout will be actually performed on all and only the supported ones |
 * | cut_drift | 0       | Cutout extrusions are adjacent to the object bounding box, this parameter adds or subtracts a delta. |
 * | cut_trim  | undef   | 3d translation applied to children() before extrusion, when set object section is modified like the «cut» parameters does in the OpenSCAD primitive projection{} |
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                                                 |
 * | ------------- | --------- | --------------------------------------------------------------------------- |
 * | $fl_thickness | Parameter | overall thickness of the cutout surface, see also fl_canonicalThickness()       |
 * | $fl_tolerance | Parameter | delta added or subtracted from the object section, see fl_canonicalTolerance()  |
 */
FL_CUTOUT     = "FL_CUTOUT";
//! test verb for library development
FL_DEPRECATED = "FL_DEPRECATED is a test verb. **DEPRECATED**";
/*!
 * composite verb serializing one ADD and ASSEMBLY operation.
 * See also variable FL_ADD and variable FL_ASSEMBLY
 */
FL_DRAW       = [FL_ADD,FL_ASSEMBLY];
/*!
 * Layout of predefined drill shapes.
 *
 * Drills can be of two types:
 *
 * - tap drill: compared to its screw, it has a smaller diameter to allow
 *   threading. According to a commonly used formula, the tap drill diameter
 *   usually can be calculated from the __nominal diameter minus the thread
 *   pitch__;
 * - clearance drill: it has a larger diameter to allow the screw to pass
 *   through. Usually equals to __nominal diameter plus clearance value__;
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                                                    |
 * | ------------- | --------- | -------------------------------------------------------------- |
 * | $fl_thickness | Parameter | material thickness to be drilled, see also fl_canonicalThickness() |
 */
FL_DRILL      = "FL_DRILL layout of predefined drill shapes (like holes with predefined screw diameter)";
//! adds a footprint to scene, usually a simplified ADD operation (see variable FL_ADD)
FL_FOOTPRINT  = "FL_FOOTPRINT adds a footprint to scene, usually a simplified FL_ADD";
//! layout of user passed accessories (like alternative screws)
FL_LAYOUT     = "FL_LAYOUT layout of user passed accessories (like alternative screws)";
//! mount shape through predefined screws
FL_MOUNT      = "FL_MOUNT mount shape through predefined screws";
//! test verb for library development
FL_OBSOLETE   = "FL_OBSOLETE is a test verb. **OBSOLETE**";
//! adds a box representing the payload of the shape
FL_PAYLOAD    = "FL_PAYLOAD adds a box representing the payload of the shape";

// Runtime behavior defaults
$FL_ADD       = is_undef($FL_ADD)       ? "ON"          : $FL_ADD;        // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_ASSEMBLY  = is_undef($FL_ASSEMBLY)  ? "ON"          : $FL_ASSEMBLY;   // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_AXES      = is_undef($FL_AXES)      ? "ON"          : $FL_AXES;       // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_BBOX      = is_undef($FL_BBOX)      ? "TRANSPARENT" : $FL_BBOX;       // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_CUTOUT    = is_undef($FL_CUTOUT)    ? "ON"          : $FL_CUTOUT;     // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_DRILL     = is_undef($FL_DRILL)     ? "ON"          : $FL_DRILL;      // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_FOOTPRINT = is_undef($FL_FOOTPRINT) ? "ON"          : $FL_FOOTPRINT;  // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_LAYOUT    = is_undef($FL_LAYOUT)    ? "ON"          : $FL_LAYOUT;     // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_MOUNT     = is_undef($FL_MOUNT)     ? "ON"          : $FL_MOUNT;      // [OFF,ON,ONLY,DEBUG,TRANSPARENT]
$FL_PAYLOAD   = is_undef($FL_PAYLOAD)   ? "DEBUG"       : $FL_PAYLOAD;    // [OFF,ON,ONLY,DEBUG,TRANSPARENT]

/*!
 * given a verb returns the corresponding modifier value
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name       | Context   | Description                                                                |
 * | ---------- | --------- | -------------------------------------------------------------------------- |
 * | $FL_<verb> | Root      | attribute of «verb» (see [Root context](../../foundation/root-context.md)) |
 */
function fl_verb2modifier(verb)  =
    verb==FL_ADD        ? $FL_ADD
  : verb==FL_ASSEMBLY   ? $FL_ASSEMBLY
  : verb==FL_AXES       ? $FL_AXES
  : verb==FL_BBOX       ? $FL_BBOX
  : verb==FL_CUTOUT     ? $FL_CUTOUT
  : verb==FL_DRILL      ? $FL_DRILL
  : verb==FL_FOOTPRINT  ? $FL_FOOTPRINT
  : verb==FL_LAYOUT     ? $FL_LAYOUT
  : verb==FL_MOUNT      ? $FL_MOUNT
  : verb==FL_PAYLOAD    ? $FL_PAYLOAD
  : assert(false,str("Unsupported verb ",verb)) undef;

/*!
 * Modifier module for verbs: applies to children the OpenSCAD modifier
 * character corresponding to «behavior».
 *
 * The verb attributes are not changed: shapes drawn through other OFL
 * modules inside a verb must follow the modifier of the verb itself, so the
 * caller passes the needed attributes explicitly (ex.
 * `fl_bb_add(bbox,$FL_ADD=$FL_BBOX)`).
 */
module fl_modifier(
  //! "OFF","ON","ONLY","DEBUG","TRANSPARENT"
  behavior
) {
  if      (behavior=="ON")                children();
  else if (behavior=="OFF")              *children();
  else if (behavior=="ONLY")             !children();
  else if (behavior=="DEBUG")            #children();
  else if (behavior=="TRANSPARENT")      %children();
  else assert(false,str("Unknown behavior ('",behavior,"')."));
}

//! deprecation message for «bad», optionally suggesting its «replacement»
function __fl_deprecated__(bad,replacement) = str(
  "***OFL DEPRECATED***: ", bad, " is deprecated and will be removed in a future release",
  is_undef(replacement) ? "." : str(", use ", replacement, " instead.")
);

/*!
 * Deprecation warning for functions: echoes the deprecation message and
 * returns «value».
 *
 * Example:
 *
 *     function old_f(x) = fl_deprecated("old_f()",new_f(x),"new_f()");
 */
function fl_deprecated(
  //! deprecated item name
  bad,
  //! value returned
  value,
  //! optional replacement name
  replacement
) = echo(__fl_deprecated__(bad,replacement)) value;

/*!
 * Deprecation warning for modules: echoes the deprecation message and
 * executes children.
 *
 * Example:
 *
 *     module old_m() fl_deprecated("old_m{}","new_m{}") new_m();
 */
module fl_deprecated(
  //! deprecated item name
  bad,
  //! optional replacement name
  replacement
) {
  echo(__fl_deprecated__(bad,replacement));
  children();
}

/*!
 * Verb list selected through the runtime attributes ($FL_ADD, $FL_DRILL…):
 * the verbs whose attribute is not "OFF".
 *
 * This is the function meant for library users writing their own scripts
 * (tests use fl_test_selectedVerbs() instead).
 *
 * Example:
 *
 *     verbs = fl_selectedVerbs(object);
 *
 * where «object» declares the verbs [FL_ADD,FL_ASSEMBLY,FL_BBOX], is
 * functionally equivalent to the following:
 *
 *     verbs = [
 *       if ($FL_AXES!="OFF")     FL_AXES,
 *       if ($FL_ADD!="OFF")      FL_ADD,
 *       if ($FL_ASSEMBLY!="OFF") FL_ASSEMBLY,
 *       if ($FL_BBOX!="OFF")     FL_BBOX,
 *     ];
 *
 * if elsewhere the attribute variables have been set like this:
 *
 *     $FL_AXES      = "OFF"
 *     $FL_ADD       = "OFF"
 *     $FL_ASSEMBLY  = "ON"
 *     $FL_BBOX      = "DEBUG"
 *
 * «verbs» will hold the following contents:
 *
 *     [FL_ASSEMBLY,FL_BBOX]
 *
 * while FL_AXES and FL_ADD are ignored since their runtime attribute is "OFF".
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name       | Context   | Description                               |
 * | ---------- | --------- | ----------------------------------------- |
 * | $FL_<verb> | Root      | attribute of each checked verb            |
 */
function fl_selectedVerbs(
  /*!
   * object whose supported verbs (see fl_supportedVerbs()) are checked, plus
   * FL_AXES always implemented by the library. Ignored when «supported» is
   * passed.
   */
  object,
  /*!
   * explicit list of verbs to be checked, replacing the object ones (ex.
   * modules not managing objects): FL_AXES is NOT automatically added.
   */
  supported
) = let(
  verbs = is_undef(supported)
    ? let(own=fl_supportedVerbs(object))
        assert(own,"object without supported verbs: pass them through «supported» or declare them in its constructor")
        [FL_AXES, each own]
    : supported
) [
  for(verb=verbs) let(
    attribute = fl_verb2modifier(verb)
  ) if (attribute!="OFF")
    assert(attribute,str("Unmapped verb ",verb)) verb
];

//**** General properties *****************************************************

// General properties
// when invoked by «type» parameter act as getters
// when invoked by «value» parameter act as property constructors
// NOTE: when called without «type» and «value» parameters, it acts as a
// constructor with undef value, usable for retrieving the key after '0' post
// indexing, as in the following examples:
// fl_connectors()[0]   ↦ "connectors"
// fl_description()[0]  ↦ "description"

function fl_connectors(type,value)  = fl_property(type,"connectors",value);
function fl_description(type,value) = fl_property(type,"description",value);
function fl_dxf(type,value)         = fl_property(type,"DXF model file",value);
function fl_engine(type,value)      = fl_property(type,"engine",value);
function fl_holes(type,value)       = assert(is_undef(value)||fl_tt_isHoleList(value),value) fl_property(type,"holes",value);
/*
 * Layout directions in floating semi-axis list form as described in
 * fl_tt_isAxisList(). Represents the list of layout directions supported by the
 * passed type.
 *
 * **NOTE:** this property is generally setup automatically by constructors
 * from normals to holes eventually defined.
 */
// function fl_layouts(type,value)      = fl_property(type,"layout direction list",value);
function fl_material(type,value,default)
                                    = fl_property(type,"material (actually a color)",value,default);
function fl_name(type,value)        = fl_property(type,"name",value);
/*!
 * When present and true indicates the object is an OFL one.
 *
 * **NOTE:** true for all the objects created by the OFL library. When used as a
 * getter on OFL alien objects it returns 'false'.
 */
function fl_native(type,value)      = fl_property(type,"OFL native type (boolean)",value,is_undef(type)?undef:false);
function fl_nominal(type,value)     = fl_property(type,"Nominal property for «type»",value);
//! Verbatim NopSCADlib definition
function fl_nopSCADlib(type,value,default)
                                    = fl_property(type,"Verbatim NopSCADlib definition",value,default);
/*!
 * List of the verbs supported by «type» (FL_AXES excluded, being always
 * implemented by the library).
 *
 * fl_vmanage{} and fl_2d_vmanage{} reject any unsupported verb before
 * generating geometry. The property is mandatory for objects managed through
 * them: an object without it is rejected too. It returns undef when the
 * property is missing.
 */
function fl_supportedVerbs(type,value) = fl_optProperty(type,"supported verbs",value);
function fl_pcb(type,value)         = fl_property(type,"embedded OFL pcb",value);
//! pay-load bounding box, it contributes to the overall bounding box calculation
function fl_payload(type,value)     = fl_property(type,"payload bounding box",value);
function fl_tag(type,value)         = fl_property(type,"product tag",value);
function fl_screw(type,value)       = fl_property(type,"screw",value);
function fl_stl(type,value)         = fl_property(type,"STL geometry file",value);
function fl_vendor(type,value)      = fl_property(type,"vendor",value);
/*!
 * Preferred cut-out directions in floating semi-axis list form as described in
 * fl_tt_isAxisList().
 */
function fl_preferredCutouts(type,value,default)  = fl_property(type,"preferred cut-out direction list",value,default);
function fl_dimensions(type,value)      = fl_property(type,"dimension line pack",value);

function fl_radius(type,value)          = fl_property(type,"radius for circle or sphere",value);

//*****************************************************************************
// Derived getters
function fl_size(type)    = fl_bb_size(type);
function fl_width(type)   = fl_size(type).x;
function fl_height(type)  = fl_size(type).y;
function fl_thick(type)   = fl_size(type).z;

//*****************************************************************************
// type check
function fl_has(type,property,check=function(value) true) =
  assert(is_string(property))
  assert(is_list(type))
  assert(is_function(check))
  let(i=search([property],type))
  i != [[]] ? assert(len(type[i[0]])==2,"Malformed type") check(type[i[0]][1]) : false;

/*!
 * Applies a Rotation Matrix for aligning fl_vector A (from) to fl_vector B (to).
 *
 * Taken from
 * [How to Calculate a Rotation Matrix to Align Vector A to Vector B in 3D](https://gist.github.com/kevinmoran/b45980723e53edeb8a5a43c49f134724)
 */
function fl_align(from,to) =
  assert(is_list(from))
  assert(is_list(to),str("to=",to))
  assert(norm(from)>0)
  assert(norm(to)>0)

  let(u1 = fl_versor(from),u2 = fl_versor(to))
  u1==u2  ? FL_I :
  // TODO: why this seems to fix previous problem with fl_S(-1)?!
  u1==-u2 ? fl_S([-1,-1,1]) : // in this case the algorithm would fails, so we use a simpler way
  let(
    axis  = cross( u1, u2 ), // cross product == prodotto vettoriale: normale al piano [u1,u2]
    cosA  = u1 * u2, // dot product == prodotto scalare: Σa[i]*b[i] nullo se u1 e u2 sono ortogonali
    k     = 1.0 / (1.0 + cosA)
  )
  [
        [(axis.x * axis.x * k) + cosA, (axis.y * axis.x * k) - axis.z, (axis.z * axis.x * k) + axis.y,0],
        [(axis.x * axis.y * k) + axis.z,(axis.y * axis.y * k) + cosA,(axis.z * axis.y * k) - axis.x,  0],
        [(axis.x * axis.z * k) - axis.y,(axis.y * axis.z * k) + axis.x,(axis.z * axis.z * k) + cosA,  0],
        [0,     0,    0,    1]
  ];

module fl_align(from,to) {
  assert(is_list(from));
  assert(is_list(to));
  assert(norm(from)>0);
  assert(norm(to)>0);

  u1 = fl_versor(from);
  u2 = fl_versor(to);
  if (u1==u2)
    children();
  else if (u1==-u2) // in this case the algorithm would fails, so we use a simpler way
    multmatrix(fl_S(-1)) children();
  else {
    axis  = cross( u1, u2 ); // cross product == prodotto vettoriale: normale al piano [u1,u2]
    cosA  = u1 * u2; // dot product == prodotto scalare: Σa[i]*b[i] nullo se u1 e u2 sono ortogonali
    k     = 1.0 / (1.0 + cosA);
    multmatrix(
      [
        [(axis.x * axis.x * k) + cosA, (axis.y * axis.x * k) - axis.z, (axis.z * axis.x * k) + axis.y,0],
        [(axis.x * axis.y * k) + axis.z,(axis.y * axis.y * k) + cosA,(axis.z * axis.y * k) - axis.x,  0],
        [(axis.x * axis.z * k) - axis.y,(axis.y * axis.z * k) + axis.x,(axis.z * axis.z * k) + cosA,  0],
        [0,     0,    0,    1]
      ])
      children();
  }
}

//! Aligns children from u1 to u2 and move to position
module fl_overlap(u1,u2,position) {
  translate(position)
    fl_align(u1,u2)
      children();
}

//! Draws a fl_vector [out|in]ward P
module fl_vector(P,outward=true,endpoint="arrow",ratio=20) {
  assert(is_list(P));
  length  = norm(P);
  d       = length / ratio;
  head_r  = 1.5 * d;

  if (norm(P)>0) {
    fl_align(FL_Z,P)
      color("grey") {
        if (outward)
          translate(fl_Z(length-head_r)) cylinder(r2=0,r1=head_r,h=head_r);
        else
          cylinder(r1=0,r2=head_r,h=head_r);
        if (outward)
          cylinder(d = d, h = length - head_r, $fn = 32);
        else
          translate(+fl_Z(head_r)) cylinder(d = d, h = length-head_r, $fn = 32);
      }
  }
}

//! Draws a fl_versor facing point P
module fl_versor(P) {
  fl_vector(fl_versor(P));
}

/*!
 * this module add the local coordinate system with 2 or 3 axes according to
 * what specified in «size» parameter.
 *
 * NOTE: to force a 2d coordinate system in place of a 3d one, is enough to
 * truncate the size from 3d to 2d like in the following example:
 *
 *     size3d = [1,2,3];
 *     fl_axes(size=[size.x,size.y]);
 */
module fl_axes(size=1,reverse=false) {
  sz  = is_list(size) ?
      assert(size.x>=0 && size.y>=0 && (size.z==undef||size.z>=0)) size :
      assert(size>=0) [size,size,size];
  fl_color("red")
    fl_vector(sz.x*FL_X,reverse==undef || !reverse);
  fl_color("green")
    fl_vector(sz.y*FL_Y,reverse==undef || !reverse);
  if (sz.z)
    fl_color("blue")
      fl_vector(sz.z*FL_Z,reverse==undef || !reverse);
}

//! Generate a shade of grey to pass to color().
function fl_grey(n) = [0.01, 0.01, 0.01] * n;

/*!
 * returns the canonical axis color when invoked by «axis»
 *
 *     X ⟹ red
 *     Y ⟹ green
 *     Z ⟹ blue
 *
 * or the corresponding color palette if invoked by «color»
 *
 * **NOTE:** «axis» and «color» are mutually exclusive.
 */
function fl_palette(color,axis) = assert(
  (color!=undef && axis==undef)||color==undef && axis!=undef,str("color=",color,",axis=",axis)
) let(
  versor = axis ?
    assert(!fl_dbg_assert() || fl_tt_isAxis(axis),axis) fl_versor(axis) :
    undef
) versor ? (
      (versor==FL_X||versor==-FL_X) ? "red" : (versor==FL_Y||versor==-FL_Y) ? "green" : (versor==FL_Z||versor==-FL_Z) ? "blue" : assert(false, axis) undef
    ) : (
      color=="bronze" ?
        "#CD7F32" :
      color=="copper red"    ?
        "#CB6D51" :
      color=="copper penny"  ?
        "#AD6F69" :
      color=="pale copper"   ?
        "#DA8A67" :
      assert(!fl_dbg_assert() || is_string(color) || fl_tt_isColor(color),color) color
    );

/*!
 * Set current color and alpha channel, using variable $fl_filament when «color»
 * is undef. When fl_dbg_color()==true, «color» information is ignored and the
 * debug modifier is applied to children(). If «color» is equal to "ignore" no
 * color is applied to children.
 */
module fl_color(color,alpha=1) {
  color = color ? color : fl_filament();
  if (fl_dbg_color())
    #children();
  else let(
    c = fl_palette(color=color)
  ) if (c=="ignore")
      children();
    else
      color(c,alpha)
        children();
}

function fl_parse_l(l,l1,def)              = (!is_undef(l) ? l   : (!is_undef(l1) ? l1    : def));
function fl_parse_radius(r,r1,d,d1,def)    = (!is_undef(r) ? r   : (!is_undef(r1) ? r1    : (!is_undef(d) ? d/2 : (!is_undef(d1) ? d1/2 : def))));
function fl_parse_diameter(r,r1,d,d1,def)  = (!is_undef(r) ? 2*r : (!is_undef(r1) ? 2*r1  : (!is_undef(d) ? d : (!is_undef(d1) ? d1 : def))));

//! true when n is multiple of m
function fl_isMultiple(n,m) = (n % m == 0);

//! true when n is even
function fl_isEven(n) = fl_isMultiple(n,2);

//! true when n is odd
function fl_isOdd(n) = !fl_isEven(n);

//**** math utils *************************************************************

function fl_XOR(c1,c2)        = (c1 && !c2) || (!c1 && c2);
//! returns the arithmetical sum of the «v» components
function fl_accum(v)          = [for(p=v) 1]*v;

//! returns a vector in which each item is the sum of the previous ones
function fl_cumulativeSum(v) = [
  for (i = [0 : len(v) - 1])
    fl_accum([for(j=[0:i]) v[j]])
];

//! solves a quadratic equation ax^2+bx+c=0 through the Quadratic Formula.
function fl_quadraticSolve(a,b,c,epsilon=$FL_EPSILON) = let(
  delta = b*b-4*a*c
) delta>epsilon ?
  let(sqrt = sqrt(delta)) [(-b+sqrt)/2/a,(-b-sqrt)/2/a] :
  -b/2/a;

/*!
 * Ascii string to number conversion function atof() by Jesse Campbell.
 *
 * Scientific notation support added by Alexander Pruss.
 *
 * Copyright © 2017, Jesse Campbell <www.jbcse.com>
 *
 * SPDX-License-Identifier: CC-BY-4.0
 */
function fl_atof(str) =
  len(str)==0 ?
    0 : let(
      expon1 = search("e", str),
      expon = len(expon1) ? expon1 : search("E", str)
    ) len(expon) ? fl_atof(fl_substr(str,pos=0,len=expon[0])) * pow(10, fl_atoi(fl_substr(str,pos=expon[0]+1)))
    : let(
      multiplyBy = (str[0] == "-") ? -1 : 1,
      str = (str[0] == "-" || str[0] == "+") ? fl_substr(str, 1, len(str)-1) : str,
      decimal = search(".", str),
      beforeDecimal = decimal == [] ? str : fl_substr(str, 0, decimal[0]),
      afterDecimal = decimal == [] ? "0" : fl_substr(str, decimal[0]+1)
    ) (multiplyBy * (fl_atoi(beforeDecimal) + fl_atoi(afterDecimal)/pow(10,len(afterDecimal))));

/*!
 * Returns the numerical form of a string
 *
 * Usage:
 *
 *     echo(fl_atoi("491585"));                 // 491585
 *     echo(fl_atoi("-15"));                    // -15
 *     echo(fl_atoi("+15"));                    // 15
 *     echo(fl_atoi("01110", 2));               // 14
 *     echo(fl_atoi("D5A4", 16));               // 54692
 *     echo(fl_atoi("-5") + fl_atoi("10") + 5); // 10
 *
 * Original code pasted from TOUL: [The OpenScad Usefull
 * Library](http://www.thingiverse.com/thing:1237203)
 *
 * Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>
 *
 * SPDX-License-Identifier: CC-BY-4.0
 */
function fl_atoi(
  //! The string to converts (representing a number)
  str,
  /*!
   * The base conversion of the number
   *
   * | Value  | Description           |
   * | ------ | --------------------- |
   * | 2      | for binary            |
   * | 10     | for decimal (default) |
   * | 16     | for hexadecimal       |
   */
  base=10,
  i=0, nb=0
) =
	i == len(str) ? (str[0] == "-" ? -nb : nb) :
	i == 0 && (str[0] == "-" || str[0] == "+") ? fl_atoi(str, base, 1) :
	fl_atoi(str, base, i + 1,
		nb + search(str[i], "0123456789ABCDEF")[0] * pow(base, len(str) - i - 1));

//**** vector *****************************************************************

/*!
 * Defines the vector signum function as a function ℝⁿ → ℝⁿ returning
 * [sign(x₁), sign(x₂), …, sign(xₙ)] when v is [x₁, x₂, …, xₙ].
 */
function fl_vector_sign(v) = [for(x=v) sign(x)];

//**** strings ****************************************************************

/*!
 *
 * Returns a substring of a string.
 *
 * Usage:
 *
 *     str = "OpenScad is a free CAD software.";
 *     echo(fl_substr(str, 12)); // "a free CAD software."
 *     echo(fl_substr(str, 12, 10)); // "a free CAD"
 *     echo(fl_substr(str, len=8)); // or fl_substr(str, 0, 8); // "OpenScad"
 *
 * Original code pasted from TOUL: [The OpenScad Useful
 * Library](http://www.thingiverse.com/thing:1237203)
 *
 * Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>
 *
 * SPDX-License-Identifier: CC-BY-4.0
 */
function fl_substr(
  //! the original string
  str,
  //! (optional): the substring position (0 by default).
  pos=0,
  //! (optional): the substring length (string length by default).
  len=-1,
  substr=""
) =
	len == 0 ?
    substr :
    len == -1 ?
      fl_substr(str, pos, len(str)-pos, substr) :
      fl_substr(str, pos+1, len-1, str(substr, str[pos]));

/*!
 * Returns a string of a concatenated vector of substrings `v`, with an optionally
 * separator `sep` between each. See also: fl_split().
 *
 * Usage:
 *     v = ["OpenScad", "is", "a", "free", "CAD", "software."];
 *     echo(fl_strcat(v));      // "OpenScadisafreeCADsoftware."
 *     echo(fl_strcat(v, " ")); // "OpenScad is a free CAD software."
 *
 * Original code pasted from TOUL: [The OpenScad Useful
 * Library](http://www.thingiverse.com/thing:1237203)
 *
 * Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>
 *
 * SPDX-License-Identifier: CC-BY-4.0
*/
function fl_strcat(
  //! The vector of string to concatenate
  v,
  //! A separator which will added between each substrings
  sep="",
  str="", i=0, j=0
) =
	i == len(v) ? str :
	j == len(v[i])-1 ? fl_strcat(v, sep,
		str(str, v[i][j], i == len(v)-1 ? "" : sep),   i+1, 0) :
	fl_strcat(v, sep, str(str, v[i][j]), i, j+1);

/*!
 * Returns a vector of substrings by cutting the string `str` each time where `sep` appears.
 * See also: fl_strcat(), str2vec()
 *
 * Usage:
 *
 *     str = "OpenScad is a free CAD software.";
 *     echo(fl_split(str));                 // ["OpenScad", "is", "a", "free", "CAD", "software."]
 *     echo(fl_split(str)[3]);              // "free"
 *     echo(fl_split("foo;bar;baz", ";"));  // ["foo", "bar", "baz"]
 *
 * Original code pasted from TOUL: [The OpenScad Useful
 * Library](http://www.thingiverse.com/thing:1237203)
 *
 * Copyright © 2015, Nathanaël Jourdane <nathanael@jourdane.net>
 *
 * SPDX-License-Identifier: CC-BY-4.0
 */
function fl_split(
  //! the original string
  str,
  //! The separator who cuts the string (" " by default)
  sep=" ",
  i=0, word="", v=[]
) =
	i == len(str) ? concat(v, word) :
	str[i] == sep ? fl_split(str, sep, i+1, "", concat(v, word)) :
	fl_split(str, sep, i+1, str(word, str[i]), v);

//**** lists ******************************************************************

module fl_kv_dump(kv_list,subject) let(
  subject = subject ? subject : fl_name(kv_list)
) echo("***SUBJECT***",subject)
  for(kv=kv_list)
    echo(str(kv[0],"=",kv[1]));

/*!
 * calculates the median INDEX of a list
 */
function fl_list_medianIndex(l) = let(
  n = len(l)
) fl_isOdd(n) ? (n+1)/2-1 : n/2-1;

//! removes till the i-indexed element from the top of list «l»
function fl_pop(l,i=0) =
  // echo(l=l,i=i)
  let(len=len(l))
  assert(!is_undef(len) && len>i,str("i=",i," len=",len))
  i>len-2 ? [] : [for(j=[i+1:len(l)-1]) l[j]];

//! push «item» on tail of list «l»
function fl_push(list,item) = [each list,item];

//! returns a sub list
function fl_list_sub(list,from,to) = let(
  to  = is_undef(to) ? len(list)-1 : to
) [for(i=from;i<=to;i=i+1) list[i]];

/*!
 * Returns the «list» head according to «n»:
 *
 * - n>0: returns the first «n» elements of «list»
 * - n<0: returns «list» minus the last «n» items
 * - n==0: returns []
 *
 * example:
 *
 *     list=[1,2,3,4,5,6,7,8,9,10]
 *     fl_list_head(list,3)==[1,2,3]
 *
 * example:
 *
 *     list=[1,2,3,4,5,6,7,8,9,10]
 *     fl_list_head(list,-7)==[1,2,3]
 */
function fl_list_head(list,n) = let(
    len=len(list)
  )
  n==0 ?
    [] :
    len==0 ?
      [] :
      n>0 ?
        +n>=len ? list : [for(i=[0 : n-1     ]) list[i]]:
        -n>=len ? []   : [for(i=[0 : len-1+n ]) list[i]];

/*!
 * Returns the «list» tail according to «n»:
 *
 * - n>0: returns the last «n» elements of «list»
 * - n<0: returns «list» minus the first «n» items
 * - n==0: returns []
 *
 * example:
 *
 *     list=[1,2,3,4,5,6,7,8,9,10]
 *     fl_list_tail(list,3)==[8,9,10]
 *
 * example:
 *
 *     list=[1,2,3,4,5,6,7,8,9,10]
 *     fl_list_tail(list,-7)==[8,9,10]
 */
function fl_list_tail(list,n) = let(
    len=len(list)
  )
  n==0 ?
    [] :
    len==0 ?
      [] :
      n>0 ?
        +n>=len ? list  : [for(i=[len-n :len-1  ]) list[i]]:
        -n>=len ? []    : [for(i=[-n    :len-1  ]) list[i]];

/*!
 * Transforms each item in «list» applying the homogeneous transformation matrix
 * «M». By default the in() and out() lambdas manage 3d points, but overloading
 * them it is possible to manage different input/output formats like in the
 * following example:
 *
 *     // list of 2d points
 *     list    = [[1,2],[3,4],[5,6]];
 *     // desired translation in 2d space
 *     t       = [1,2];
 *     // translation matrix
 *     M       = fl_T(t);
 *     result  = fl_list_transform(
 *       list,
 *       M,
 *       // extend a 2d point into 3d space plane Z==0
 *       function(2d) [2d.x,2d.y,0],
 *       // conversion from 3d to 2d space again
 *       function(3d) [3d.x,3d.y]
 *     );
 *     // «expected» result is a list of translated 2d points
 *     expected = [for(item=list) item+t];
 *     assert(result==expected);
 *
 */
function fl_list_transform(list,M,in=function(p) p,out=function(p) p)  = [
  for(p=[for(p=list) fl_transform(M,in(p))]) out(p)
];

/*!
 * pack two list in a new one like in the following code:
 *
 *     labels = ["label 1", "label 2", "label 3", "label 4"];
 *     values = [1, 2, 3];
 *     result = fl_list_pack(labels,values);
 *
 * if equivalent to:
 *
 *     result = [
 *       ["label 1",  1     ],
 *       ["label 2",  2     ],
 *       ["label 3",  3     ],
 *       ["label 4",  undef ]
 *     ]
 */
function fl_list_pack(left,right) = let(
  l_len = assert(is_list(left))   len(left),
  r_len = assert(is_list(right))  len(right)
) [
  for(i=[0:max(l_len,r_len)-1]) [i<l_len ? left[i] : undef, i<r_len ? right[i] : undef]
];

function fl_list_ValueFilter(
  /*!
   * Key to be searched in an item. When used the standard property keys
   * the property getter can be used for retrieving the keys like in the
   * following examples.
   *
   * example 1: property key for the knurl nuts 'thread' type
   *
   *     fl_knut_thread()[0]
   *
   * example 2: property key for general 'nominal' property
   *
   *     fl_nominal()[0]
   *
   */
  getter,
  /*!
   * property selection in form `[operator,value]` where «operator» can be:
   *
   * - "="      : equal to
   * - "≅"      : approximately equal to
   * - "<"      : less than
   * - "≤"|"<=" : less than or equal to
   * - ">"      : greater than
   * - "≥"|">=" : greater than or equal to
   * - "≠"|"!=" : not equal to
   *
   * a scalar <value> means ["=",value]
   */
  select,
  default,
  transform=function(_value_) _value_,
  epsilon = $FL_EPSILON
) = let(
  select    = assert(!is_undef(select)) is_list(select) ? select : ["=",select],
  operator  = select[0],
  required  = select[1]
) function(list) let(
  value = transform(getter(list, default))
) (
  operator=="="                     ? value==required :
  operator=="≅"                     ? assert(epsilon) abs(value-required)<=epsilon :
  operator=="<"                     ? value<required :
  (operator=="≤" || operator=="<=") ? value<=required :
  operator==">"                     ? value>required :
  (operator=="≥" || operator==">=") ? value>=required :
  assert(operator=="≠"||operator=="!=",str("Unknown operator '",operator,"'")) value!=required
);

/*!
 * Filter constructor for fl_list_filter() to be used on list of 'objects'.
 *
 * NOTE: a list of 'objects' is a list in which each elementi is a [key,value] list.
 */
function fl_list_PropertyFilter(
  /*!
   * Key to be searched in an item. When used the standard property keys
   * the property getter can be used for retrieving the keys like in the
   * following examples.
   *
   * example 1: property key for the knurl nuts 'thread' type
   *
   *     fl_knut_thread()[0]
   *
   * example 2: property key for general 'nominal' property
   *
   *     fl_nominal()[0]
   *
   */
  key,
  /*!
   * property selection in form `[operator,value]` where «operator» can be:
   *
   * - "="      : equal to
   * - "≅"      : approximately equal to
   * - "<"      : less than
   * - "≤"|"<=" : less than or equal to
   * - ">"      : greater than
   * - "≥"|">=" : greater than or equal to
   * - "≠"|"!=" : not equal to
   *
   * a scalar <value> means ["=",value]
   */
  select,
  default,
  transform=function(_value_) _value_,
  epsilon = $FL_EPSILON
) = let(
  select    = is_list(select) ? assert(!is_undef(select[0])&&!is_undef(select[1]),select) select : assert(!is_undef(select)) ["=",select],
  operator  = select[0],
  required  = select[1]
) function(item) let(
  value     = transform(fl_property(type=item, key=key, default=default))
) (
  operator=="="                     ? value==required :
  operator=="≅"                     ? assert(epsilon) abs(value-required)<=epsilon :
  operator=="<"                     ? value<required :
  (operator=="≤" || operator=="<=") ? value<=required :
  operator==">"                     ? value>required :
  (operator=="≥" || operator==">=") ? value>=required :
  assert(operator=="≠"||operator=="!=",str("Unknown operator '",operator,"'")) value!=required
);

/*!
 * return the items from «list» matching a list of conditions.
 *
 * example 1: filter out numbers from a list of heterogeneous values
 *
 *     heters = ["a", 4, -1, false, 5, "a string"];
 *     nums   = fl_list_filter(heters,function(item) is_num(item));
 *
 * the returned list «nums» is equal to `[4, -1, 5]`
 *
 * example 2: include only items matching two conditions executed in sequence:
 *
 * 1. is a number
 * 2. is positive
 *
 *     let(
 *       list      = ["a", 4, -1, false, 5, "a string"],
 *       expected  = [4,5],
 *       result    = fl_list_filter(list,[
 *         function(item) is_num(item),// check if number (first)
 *         function(item) item>0       // check if positive (last)
 *       ])
 *     ) assert(result==expected,result) echo(result=result);
 *
 * **NOTE:** filter execution order is the same of their occurrence in
 * «filters». In the example above the list is first reduced to just the
 * numbers, then each remaining item is checked for positiveness.
 */
function fl_list_filter(
  //! the list to be filtered
  list,
  //! either a function literal or a list of function literals called on each «list» item
  filter
) = let(
  filter  = is_list(filter) ? filter : filter ? [filter] : [],
  len     = len(filter)
)
len==0 ?
  list :
  let(
    current = filter[0],
    result  = [for(item=list) if (current(item)) item]
  ) fl_list_filter(result,fl_list_tail(filter,-1));

/*!
 * Return the «list» item with max score. Return undef if «list» is empty.
 */
function fl_list_max(
  list,
  /*!
   * function that assigns a score to an element in the «list»: default to item
   * itself.
   */
  score=function(item) item
) =
  assert(is_list(list),list)
  list==[] ? undef : len(list)==1 ? list[0]
  : let(
      head  = list[0],
      rest  = [for(i=[1:len(list)-1]) list[i]],
      other = fl_list_max(rest,score)
    ) score(head)>score(other) ? head : other;

/*!
 * Return the «list» item with min score. Return undef if «list» is empty.
 */
function fl_list_min(
  list,
  /*!
   * function that assigns a score to an element in the «list»: default to item
   * itself.
   */
  score=function(item) item
) =
  assert(is_list(list),list)
  list==[] ? undef : len(list)==1 ? list[0]
  : let(
      head  = list[0],
      rest  = [for(i=[1:len(list)-1]) list[i]],
      other = fl_list_min(rest,score)
    ) score(head)<score(other) ? head : other;

//! strips duplicates from a «dict»
function fl_list_unique(dict) =
  len(dict)<2 ? dict : let(
    // this lambda isolates the first list element (head) from the rest
    split     = function (list) let(
      len = len(list)
    ) assert(len>1,str("list must contain at least 2 items (",len,")"))
      len==2 ? [list[0],[list[1]]]
      : let(
        head  = list[0],
        tail  = [for(i=[1:len-1]) list[i]]
      ) [head,tail],
    // search    = function(match,list) [for(i=[0:len(list)-1]) if (list[i]==match) i],
    partition = split(dict),
    head      = partition[0],
    tail      = partition[1],
    result    = fl_list_unique(tail),
    missing   = search([head],result)==[[]]
  ) missing ? concat([head],result) : result;

//! quick sort «vec» (from [oampo/missile](https://github.com/oampo/missile))
function fl_list_sort(vec,cmp=function(e1,e2) (e1-e2)) =
  vec==[] ? vec :
  let(
    pivot = vec[floor(len(vec)/2)],
    below = [for (e=vec) if (cmp(e,pivot)<0)  e],
    equal = [for (e=vec) if (cmp(e,pivot)==0) e],
    above = [for (e=vec) if (cmp(e,pivot)>0)  e]
  ) concat(fl_list_sort(below,cmp), equal, fl_list_sort(above,cmp));

/*!
 * Logic AND between two lists.
 *
 * Example:
 *
 *     a         = [   +X,+Y,-Y,-Z],
 *     b         = [-X      ,-Y,-Z],
 *     result    = fl_list_AND(a,b),
 *     expected  = [-Y,-Z]
 *
 */
function fl_list_AND(a,b,index_only=false) = [for(i=search(a,b)) if (i!=[]) index_only ? i : b[i]];

/*!
 * Groups the «list» items by the value returned by «func»: returns a list
 * with a row for each «range» value, each row containing the items for which
 * «func» returns that value.
 *
 * example:
 *
 *       list = [
 *         ["first", 7],
 *         ["second",9],
 *         ["third", 9],
 *         ["fourth",2],
 *         ["fifth", 2],
 *       ];
 *
 *       result   = fl_list_organize(list=list, range=[0:10], func=function(item) item[1]);
 *
 * is functionally equal to:
 *
 *       result = [
 *         [], //  0
 *         [], //  1
 *         [   //  2
 *           ["fourth", 2],
 *           ["fifth",  2]
 *         ],
 *         [], // 3
 *         [], // 4
 *         [], // 5
 *         [], // 6
 *         [   // 7
 *           ["first", 7]
 *         ],
 *         [], // 8
 *         [   // 9
 *           ["second", 9], ["third", 9]
 *         ],
 *         []  // 10
 *       ];
 */
function fl_list_organize(list,range,func) =
  [for(value=range)
    [for(item=list) let(property=func(item)) if (property==value) item]
  ];

//**** inventory **************************************************************

/*!
 * Inventory constructor: returns «objects» after having verified that every
 * object has a «name» property and that names are unique inside the
 * inventory.
 *
 * Example:
 *
 *     FL_PCB_INV = fl_Inventory([
 *       FL_PCB_RPI4,
 *       FL_PCB_VIM1,
 *     ]);
 */
function fl_Inventory(
  //! list of objects
  objects
) = let(
  names = fl_inv_names(objects),
  dups  = [
    for(i=[0:1:len(names)-1])
      if (len([for(name=names) if (name==names[i]) name])>1) names[i]
  ]
) assert(dups==[],str("Duplicate names in inventory: ",fl_list_unique(dups))) objects;

//! returns the list of the object names present in «inventory»
function fl_inv_names(inventory) = [for(item=inventory) fl_name(item)];

/*!
 * Returns the object in «inventory» whose name is equal to «name», undef when
 * not found. Since names are unique inside an inventory (see fl_Inventory()),
 * an error is raised when more than one object is found.
 */
function fl_inv_lookup(inventory,name) = let(
  found = [for(item=inventory) if (fl_name(item)==name) item]
) assert(len(found)<=1,str("Duplicate name '",name,"' in inventory"))
  found ? found[0] : undef;

//**** object getters *********************************************************

/*!
 * Optional getter, no error when property is not found.
 *
 * Return «default» when «type» is undef or empty, or when «key» is not found.
 * When the property value is a function literal, the returned value is the
 * result of its invocation with «type», «key» and «default» as parameters
 * (see also fl_get()).
 *
 * | type    | key     | default | key found | result    | semantic |
 * | ------- | ------- | ------- | --------- | --------- | -------- |
 * | undef   | *       | *       | *         | default   | GETTER   |
 * | defined | defined | *       | false     | default   | GETTER   |
 * | defined | defined | *       | true      | value     | GETTER   |
 *
 * **ERROR** in all the other cases
 */
function fl_optional(type,key,default) =
  type==undef ? default : let(r=search([key],type))
    r!=[[]] ? (let(value=type[r[0]][1]) is_function(value) ? value(type,key,default) : value) : default;

/*!
 * Mandatory property getter with default value when not found
 *
 * Never return undef.
 *
 * | type    | key     | default | key found | result    | semantic |
 * | ------- | ------- | ------- | --------- | --------- | -------- |
 * | defined | defined | *       | true      | value     | GETTER   |
 * | defined | defined | defined | false     | default   | GETTER   |
 *
 * **ERROR** in all the other cases
 */
function fl_get(type,key,default) =
  assert(key!=undef)
  assert(type!=undef)
  let(index_list=search([key],type))
  index_list != [[]]
  ? (let(value=type[index_list[0]][1]) is_function(value) ? value(type,key,default) : value)
  : assert(default!=undef,str("Key not found ***",key,"*** in ",type)) default;

//**** key/values *************************************************************

/*!
 * Property getter with default value when not found. Depending on the stored
 * or default value it can return undef. When acting as a getter, a default
 * value == undef means that the property is mandatory (so error is returned
 * when key is not found).
 *
 * | type    | key      | new     | mandatory   | key found | result    | semantic
 * | ---     | ---      | ---     | ---         | ---       | ---       | ---
 * | undef   | defined  | undef   | *           | *         | key       | OTHER
 * | undef   | defined  | defined | *           | *         | [key,new] | SETTER
 * | defined | defined  | *       | *           | true      | value     | GETTER
 * | defined | defined  | *       | undef/false | false     | default   | GETTER
 *
 * **ERROR** in all the other cases
 */
function fl_new_property(type,key,new,default,mandatory) = let(
  mandatory = default!=undef ? false : mandatory
) assert(key!=undef)
  type ? (
    // getter
    let(
      index_list  = search([key],type)
    ) index_list != [[]] ?
        // key found
        (
          let(
            current = type[index_list[0]][1]
          ) is_function(current) ? current(type,key,default) : current
        ) :
        // key not found
        assert(!mandatory) default) :
  is_undef(new) ?
    // key retrieval
    key :
    // setter
    [key,new];

/*!
 * 'bipolar' property helper:
 *
 * - type/key{/default} ↦ returns the property value (error if key not found)
 * - key{/value}        ↦ returns the property [key,value] (acts as a property constructor)
 *
 * It concentrates property key definition reducing possible mismatch when
 * referring to property key in the more usual getter/setter function pair.
 *
 * This getter never return undef.
 *
 * | type    | key     | default | key found | result      | semantic |
 * | ------- | ------- | ------- | --------- | ----------- | -------- |
 * | undef   | defined | undef   | *         | [key,value] |  SETTER  |
 * | defined | defined | *       | true      | value       |  GETTER  |
 * | defined | defined | defined | false     | default     |  GETTER  |
 *
 * **ERROR** in all the other cases
 */
function fl_property(type,key,value,default)  =
  assert(key!=undef)
  type!=undef
  ? fl_get(type,key,default)              // property getter
  : assert(default==undef)  [key,value];  // property constructor

/*!
 * 'bipolar' optional property helper:
 *
 * - type/key{/default} ↦ returns the property value (no error if property not found)
 * - key{/value}        ↦ returns the property [key,value] (acts as a property constructor)
 *
 * This getter returns 'undef' when the key is not found and no default is passed.
 *
 * | type    | key     | default | key found | result      | semantic |
 * | ------- | ------- | ------- | --------- | ----------- | -------- |
 * | undef   | defined | undef   | *         | [key,value] | SETTER   |
 * | defined | defined | *       | true      | value       | GETTER   |
 * | defined | defined | *       | false     | default     | GETTER   |
 *
 * **ERROR** in all the other cases
 */
function fl_optProperty(type,key,value,default) =
  type!=undef ? fl_optional(type,key,default) : fl_property(key=key,value=value);

//**** base geometry **********************************************************

function fl_versor(v) = assert(is_list(v),v) v / norm(v);

function fl_isParallel(a,b,exact=true) = let(prod = fl_versor(a)*fl_versor(b)) (exact ? prod : abs(prod))==1;

function fl_isOrthogonal(a,b) = a*b==0;

//**** string utilities *******************************************************

function fl_str_upper(s) = let(len=len(s))
  len==0 ? ""
  : len==1 ? let(
      c   = s[0],
      cp  = ord(c),
      uc = cp>=97 && cp<=122 ? str(chr(ord(c)-32)) : c
    ) uc
  : str(fl_str_upper(s[0]),fl_str_upper([for(i=[1:len-1]) s[i]]));

function fl_str_lower(s) = let(
    len=len(s)
  )
  len==0 ? ""
  : len==1 ? let(
      c   = s[0],
      cp  = ord(c),
      lc = cp>=65 && cp<=90 ? str(chr(ord(c)+32)) : c
    ) lc
  : str(fl_str_lower(s[0]),fl_str_lower([for(i=[1:len-1]) s[i]]));

//! return a string that is the concatenation of all the list members
function fl_str_concat(list) =
  assert(is_list(list))
  len(list)==0 ? ""
  : len(list)==1 ? list[0]
  : let(
    first=list[0],
    rest=[for(i=[1:len(list)-1]) list[i]]
  ) str(first,fl_str_concat(rest));

//! recursively flatten infinitely nested list
function fl_list_flatten(list) =
  assert(is_list(list))
  [
    for (i=list) let(sub = is_list(i) ? fl_list_flatten(i) : [i])
      for (i=sub) i
  ];

function fl_list_has(list,item) = len(fl_list_filter(list,function(curr) curr==item))>0;

/*****************************************************************************
 * Common parameter helpers
 *****************************************************************************/

//**** Global getters *********************************************************

/*!
 * Default color for printable items (i.e. artifacts)
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name         | Context   | Description                         |
 * | ------------ | --------- | ----------------------------------- |
 * | $fl_filament | Parameter | color name, "DodgerBlue" when undef |
 */
function fl_filament() =
  is_undef($fl_filament) ?
    "DodgerBlue" :
    assert(is_string($fl_filament)) $fl_filament;

//**** Common parameter helpers ***********************************************

/*!
 * The function takes an unordered pair of two opposite signed values and
 * returns an ordered list with the negative value at position 0 and the
 * positive at position 1.
 *
 * When the input is a scalar, its absolute value will be used for both
 * negative/positive values with sign flag set accordingly.
 *
 * This type is used for storing semi-axis related values like - for example -
 * thickness values. The transformed value is still compatible with the passed
 * input, so can be safely forwarded to other signed-value parameters. Otoh, it
 * simplifies the fetch of its components once 'normalized' in fixed-form with
 * negative/positive parts at index 0/1 respectively.
 *
 * Example 1:
 *
 *     ordered    = fl_list_SignedPair([+3,-7]);
 *
 * «ordered» is equal to `[-7,+3]`.
 *
 * Example 2:
 *
 *     ordered    = fl_list_SignedPair(-5);
 *
 * «ordered» is now equal to `[-5,+5]`.
 *
 * This type is used - for example - for specifying a thickness value along an
 * axis.
 */
function fl_parm_SignedPair(list) =
    is_undef(list)  ? [0,0]
  : is_list(list)   ?
    list==[] ? [0,0]
    : let(
        negative = let(m=min(list)) m<0 ? m : 0,
        positive = let(m=max(list)) m>0 ? m : 0
      ) [negative,positive]
  : assert(is_num(list),list) [-abs(list),abs(list)];

/*!
 * Constructor for the octant parameter from values as passed by customizer
 * (see fl_octant() for the semantic behind).
 *
 * Each dimension can assume one out of the following values:
 *
 * - "undef": mapped to undef
 * - "-1","0","+1": mapped to -1,0,+1 respectively
 * - -1,0,+1: untouched
 */
function fl_parm_Octant(x,y,z) = let(
  o_x = x=="undef" ? undef : is_string(x) ? let(value=fl_atoi(x)) assert(is_num(value)) value : x,
  o_y = y=="undef" ? undef : is_string(y) ? let(value=fl_atoi(y)) assert(is_num(value)) value : y,
  o_z = z=="undef" ? undef : is_string(z) ? let(value=fl_atoi(z)) assert(is_num(value)) value : z
) [
  assert(is_undef(o_x)||o_x==0||abs(o_x)==1,x) o_x,
  assert(is_undef(o_y)||o_y==0||abs(o_y)==1,y) o_y,
  assert(is_undef(o_z)||o_z==0||abs(o_z)==1,z) o_z
];

//**** Parameter context ******************************************************

/*!
 * Parameter context value from its string form, meant for the OpenSCAD
 * customizer (that can't represent «undef» nor nested lists). Non string
 * values are returned unchanged, so the getters of the parameter context
 * accept both forms (see fl_canonicalClearance(), fl_canonicalTolerance()
 * and fl_canonicalThickness()).
 *
 * String format (blanks are ignored):
 *
 * | String                 | Result                    |
 * | ---------------------- | ------------------------- |
 * | `"undef"` or `""`      | «undef»                   |
 * | `"0.3"`                | `0.3`                     |
 * | `"-z=2"`               | `[[0,0],[0,0],[2,0]]`     |
 * | `"±x=1, +z=2.5"`       | `[[1,1],[0,0],[0,2.5]]`   |
 *
 * In the semi-axis form every comma separated item is a
 * `«semi-axis»=«number»` pair, «semi-axis» being a sign (`-`, `+`, `±` or
 * its synonym `+-`) followed by an axis letter (`x`, `y`, `z` case
 * insensitive). Semi-axes not listed are 0, the last item wins on repeated
 * ones.
 */
function fl_parm_parse(
  //! string form or value
  value
) = let(
    number  = function(s) assert(
        len(s)>0 && len([for(c=s) if (search(c,"0123456789.+-eE")==[]) c])==0,
        str("invalid number '",s,"' in parameter context string '",value,"'")
      ) fl_atof(s),
    // [«axis index»,«list of sides»] from a semi-axis literal
    semiaxis = function(s) let(
        sign  = fl_substr(s,0,len(s)-1),
        axis  = search(s[len(s)-1],"xyzXYZ"),
        sides = sign=="-" ? [0] : sign=="+" ? [1] : sign=="±" || sign=="+-" ? [0,1] : undef
      ) assert(axis!=[] && sides,str("invalid semi-axis '",s,"' in parameter context string '",value,"'"))
        [axis[0]%3,sides]
  ) !is_string(value) ? value
  : let(
      s = fl_str_concat([for(c=value) if (c!=" ") c])
    ) s=="" || s=="undef" ? undef
    : search("=",s)==[] ? number(s)
    : let(
        kvs = [for(item=fl_split(s,",")) let(kv=fl_split(item,"="))
          assert(len(kv)==2,str("invalid item '",item,"' in parameter context string '",value,"'"))
          [semiaxis(kv[0]),number(kv[1])]
        ]
      ) [for(a=[0:2]) [for(side=[0,1]) let(
          set = [for(kv=kvs) if (kv[0][0]==a && fl_isSet(side,kv[0][1])) kv[1]]
        ) set==[] ? 0 : set[len(set)-1]
      ]];

/*!
 * Parameter context dump (mainly used for debug)
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description  |
 * | ------------- | --------- | ------------ |
 * | $fl_clearance | Parameter | dumped value |
 * | $fl_thickness | Parameter | dumped value |
 * | $fl_tolerance | Parameter | dumped value |
 */
module fl_parm_dump()
  echo(
    $fl_clearance = $fl_clearance,
    $fl_thickness = $fl_thickness,
    $fl_tolerance = $fl_tolerance
  ) children();

/*!
 * Canonical form of a parameter context value: full semi-axis list, or «undef»
 * when «value» is not set. A single value list [v] is a shortcut for [v,v].
 */
function __fl_parm_axisVList__(name,value) = let(
  // is_undef() first: the variable could be never set
  parsed  = is_undef(value) ? undef : fl_parm_parse(value),
  list    = is_list(parsed) ?
    [for(pair=parsed) is_list(pair) && len(pair)==1 ? [pair[0],pair[0]] : pair] :
    parsed
) is_undef(list)  ? undef :
  is_num(list)    ? [for(i=[0:2]) [list,list]] :
  assert(
    fl_tt_isAxisVList(list,element=function(x) is_num(x)),
    str(name," must be a scalar or a full semi-axis list [[-X,+X],[-Y,+Y],[-Z,+Z]]: ",parsed)
  ) list;

/*!
 * Value of a full semi-axis list along «axis». When «axis» is «undef» the list
 * is converted to scalar: all the semi-axes must have the same value.
 */
function __fl_parm_axisValue__(name,list,axis) = let(
  i = is_undef(axis) ? undef : axis.x ? 0 : axis.y ? 1 : assert(axis.z,axis) 2
) !is_undef(i) ? list[i][axis[i]<0 ? 0 : 1] :
  assert(
    [for(pair=list,v=pair) if (v!=list[0][0]) v]==[],
    str(name," can't be converted to scalar, its semi-axes have different values: ",list)
  ) list[0][0];

/*!
 * Clearance in canonical form: scalar, or «undef» when $fl_clearance is not
 * set. $fl_clearance can be expressed in string form too (see
 * fl_parm_parse()).
 *
 * **NOTE:** meant for library internals, use fl_clearance() for reading the
 * value.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description      |
 * | ------------- | --------- | ---------------- |
 * | $fl_clearance | Parameter | scalar clearance |
 */
function fl_canonicalClearance(
  //! value returned when $fl_clearance is not set
  default
) = let(
  // is_undef() first: no warning when $fl_clearance was never set
  value = is_undef($fl_clearance) ? undef : fl_parm_parse($fl_clearance)
) assert(is_undef(value) || is_num(value),str("$fl_clearance must be a scalar: ",value))
  is_undef(value) ? default : value;

/*!
 * Returns the clearance value.
 *
 * Since the clearance canonical form is a scalar, «axis» is ignored.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                   |
 * | ------------- | --------- | ----------------------------- |
 * |               | Parameter | see fl_canonicalClearance()   |
 */
function fl_clearance(
  //! axis for which to retrieve the clearance (currently ignored)
  axis,
  //! value returned when $fl_clearance is not set
  default=0
) = fl_canonicalClearance(default);

/*!
 * Tolerance in canonical form: full semi-axis list, or «undef» when
 * $fl_tolerance is not set. The accepted formats are the same of
 * fl_canonicalThickness().
 *
 * **NOTE:** meant for library internals, use fl_tolerance() for reading the
 * value.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                         |
 * | ------------- | --------- | ----------------------------------- |
 * | $fl_tolerance | Parameter | tolerance, scalar or semi-axis list |
 */
function fl_canonicalTolerance(
  //! scalar or semi-axis list used when $fl_tolerance is not set
  default
) = let(
  name  = "$fl_tolerance",
  value = __fl_parm_axisVList__(name,is_undef($fl_tolerance) ? undef : $fl_tolerance)
) is_undef(value) ? __fl_parm_axisVList__(name,default) : value;

/*!
 * Returns the tolerance value along a given axis.
 *
 * When «axis» is omitted the tolerance is converted to scalar: an error is
 * raised if the semi-axes have different values.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                   |
 * | ------------- | --------- | ----------------------------- |
 * |               | Parameter | see fl_canonicalTolerance()   |
 */
function fl_tolerance(
  /*!
   * The axis for which to retrieve the tolerance (e.g., X, Y, Z or their
   * equivalent form [1,0,0], [0,1,0], [0,0,1]).
   */
  axis,
  //! value returned when $fl_tolerance is not set
  default=0
) = let(
  value = fl_canonicalTolerance()
) is_undef(value) ? default : __fl_parm_axisValue__("$fl_tolerance",value,axis);

/*!
 * Thickness in canonical form: full semi-axis list, or «undef» when
 * $fl_thickness is not set.
 *
 * The returned value is a full semi-axis number list reporting thickness along
 * the six semi-axes directions. This returned value is built from the
 * $fl_thickness variable value expressed in two possible formats:
 *
 * 1. simple scalar number
 * 2. full semi-axis number list
 *
 * In the first case, the returned values will be
 *
 *     [
 *       [«scalar»,«scalar»], // -X and +X thickness
 *       [«scalar»,«scalar»], // -Y and +Y thickness
 *       [«scalar»,«scalar»]  // -Z and +Z thickness
 *     ]
 *
 * In the second, the returned value will be the same full semi-axis number list
 * provided by the variable value. When both the semi-axes of an axis share the
 * same value, the pair can be shortened to a single value list: `[[1],[1],[2,3]]`
 * is the same as `[[1,1],[1,1],[2,3]]`.
 *
 * Both formats can be expressed in string form too (see fl_parm_parse()).
 *
 * **NOTE:** meant for library internals, use fl_thickness() for reading the
 * value.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                         |
 * | ------------- | --------- | ----------------------------------- |
 * | $fl_thickness | Parameter | thickness, scalar or semi-axis list |
 */
function fl_canonicalThickness(
  //! scalar or semi-axis list used when $fl_thickness is not set
  default
) = let(
  name  = "$fl_thickness",
  value = __fl_parm_axisVList__(name,is_undef($fl_thickness) ? undef : $fl_thickness)
) is_undef(value) ? __fl_parm_axisVList__(name,default) : value;

/*!
 * Returns the thickness value along a given axis.
 *
 * When «axis» is omitted the thickness is converted to scalar: an error is
 * raised if the semi-axes have different values.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name          | Context   | Description                   |
 * | ------------- | --------- | ----------------------------- |
 * |               | Parameter | see fl_canonicalThickness()   |
 */
function fl_thickness(
  /*!
   * The axis for which to retrieve the thickness (e.g., X, Y, Z or their
   * equivalent form [1,0,0], [0,1,0], [0,0,1]).
   */
  axis,
  //! value returned when $fl_thickness is not set
  default=0
) = let(
  value = fl_canonicalThickness()
) is_undef(value) ? default : __fl_parm_axisValue__("$fl_thickness",value,axis);

//**** Cutout standard parameters *********************************************

/*!
 * Helper to setup FL_CUTOUT «cut_dirs» parameter.
 *
 * NOTE: this is NOT a property getter
 */
function fl_cut_dirs(value,type)  = is_undef(value) ? fl_preferredCutouts(type) : assert(is_list(value)) value;

//**** Runtime context helpers ************************************************

/*!
 * Root context dump (mainly used for debug)
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name       | Context   | Description            |
 * | ---------- | --------- | ---------------------- |
 * | $FL_<verb> | Root      | dumped verb attributes |
 */
module fl_root_dump()
  echo(
    $FL_ADD        = $FL_ADD       ,
    $FL_ASSEMBLY   = $FL_ASSEMBLY  ,
    $FL_AXES       = $FL_AXES      ,
    $FL_BBOX       = $FL_BBOX      ,
    $FL_CUTOUT     = $FL_CUTOUT    ,
    $FL_DRILL      = $FL_DRILL     ,
    $FL_FOOTPRINT  = $FL_FOOTPRINT ,
    $FL_LAYOUT     = $FL_LAYOUT    ,
    $FL_MOUNT      = $FL_MOUNT     ,
    $FL_PAYLOAD    = $FL_PAYLOAD
  ) children();

/*!
 * Debug context constructor module. This constructor setup its context special
 * variables according to its parameters, then executes a children() call. The
 * typical usage is the following:
 *
 *     fl_dbg_Context(...) {
 *       // here the children modules invocations
 *       ...
 *     }
 *
 * The debug context is constituted by the following special variables:
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name            | Context   | Description                                                                                                             |
 * | --------------- | --------- | ----------------------------------------------------------------------------------------------------------------------- |
 * | $dbg_Assert     | Debug     | (bool) when true, debug assertions are executed                                                                         |
 * | $dbg_Color      | Debug     | (bool) when true, fl_color{} will be set to debug                                                                       |
 * | $dbg_Components | Debug     | (string\|string list) string or list of strings equals to the component label of which debug information will be shown |
 * | $dbg_Dimensions | Debug     | (bool) when true, dimension lines are shown                                                                             |
 * | $dbg_Labels     | Debug     | (bool) when true, symbol labels are shown                                                                               |
 * | $dbg_Symbols    | Debug     | (bool) when true symbols are shown                                                                                      |
 *
 * OFL provides also a list of getters for all the special variables used:
 *
 * | Name             | Getter              |
 * | ---              | ---                 |
 * | $dbg_Assert      | fl_dbg_assert()     |
 * | $dbg_Color       | fl_dbg_color()      |
 * | $dbg_Components  | fl_dbg_components() |
 * | $dbg_Dimensions  | fl_dbg_dimensions() |
 * | $dbg_Labels      | fl_dbg_labels()     |
 * | $dbg_Symbols     | fl_dbg_symbols()    |
 *
 * See also: fl_dbg_dump{}.
 */
module fl_dbg_Context(
  //! when true, symbol labels are shown
  labels  = false,
  //! when true symbols are shown
  symbols = false,
  /*!
   * a string or a list of strings equals to the component label of which
   * direction information will be shown
   */
  components,
  //! dimension lines
  dimensions = false,
  //! enable or disable assertions
  assertions = false,
  color = true
) let(
  $dbg_Dimensions = dimensions,
  $dbg_Color      = color,
  $dbg_Symbols    = symbols,
  $dbg_Labels     = labels,
  $dbg_Components = components[0]=="none" ? undef : components,
  $dbg_Assert     = assertions
) children();

/*!
 * Debug context dump and children() execution.
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name | Context | Description                                         |
 * | ---- | ------- | --------------------------------------------------- |
 * |      | Debug   | see fl_dbg_Context{} (all its variables are dumped) |
 */
module fl_dbg_dump()
  echo(
    $dbg_Dimensions = $dbg_Dimensions,
    $dbg_Color      = $dbg_Color     ,
    $dbg_Symbols    = $dbg_Symbols   ,
    $dbg_Labels     = $dbg_Labels    ,
    $dbg_Components = $dbg_Components,
    $dbg_Assert     = $dbg_Assert
  ) children();

/*!
 * When true debug asserts are turned on
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name        | Context   | Description          |
 * | ----------- | --------- | -------------------- |
 * | $dbg_Assert | Debug | see fl_dbg_Context{} |
 */
function fl_dbg_assert() =
  is_undef($dbg_Assert) ? false : assert(is_bool($dbg_Assert)) $dbg_Assert;

/*!
 * When true OFL color debug is enabled
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name       | Context   | Description          |
 * | ---------- | --------- | -------------------- |
 * | $dbg_Color | Debug | see fl_dbg_Context{} |
 */
function fl_dbg_color() =
  is_undef($dbg_Color) ? false : assert(is_bool($dbg_Color)) $dbg_Color;

/*!
 * checks if component «label» is marked for debugging
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name            | Context   | Description          |
 * | --------------- | --------- | -------------------- |
 * | $dbg_Components | Debug | see fl_dbg_Context{} |
 */
function fl_dbg_components(label) =
  is_undef($dbg_Components) ?
    false :
    let(components = $dbg_Components)
    is_list(components) ?
      search([label],components)!=[[]] :
      assert(is_string(components),str("debug information must be a string or a list of strings: ", components)) components==label;

/*!
 * When true dimension lines are turned on
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name            | Context   | Description          |
 * | --------------- | --------- | -------------------- |
 * | $dbg_Dimensions | Debug | see fl_dbg_Context{} |
 */
function fl_dbg_dimensions() =
  is_undef($dbg_Dimensions) ?
    false :
    assert(is_bool($dbg_Dimensions),$dbg_Dimensions) $dbg_Dimensions;

/*!
 * When true debug labels are turned on
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name        | Context   | Description          |
 * | ----------- | --------- | -------------------- |
 * | $dbg_Labels | Debug | see fl_dbg_Context{} |
 */
function fl_dbg_labels() =
  is_undef($dbg_Labels) ?
    false :
    assert(is_bool($dbg_Labels),$dbg_Labels) $dbg_Labels;

/*!
 * When true debug symbols are turned on
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name         | Context   | Description          |
 * | ------------ | --------- | -------------------- |
 * | $dbg_Symbols | Debug | see fl_dbg_Context{} |
 */
function fl_dbg_symbols() =
  is_undef($dbg_Symbols) ?
    false :
    assert(is_bool($dbg_Symbols),$dbg_Symbols) $dbg_Symbols;

/*!
 * return true if any of the debug flag is turned on, false otherwise
 *
 * Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):
 *
 * | Name | Context   | Description                                          |
 * | ---- | --------- | ---------------------------------------------------- |
 * |      | Parameter | see fl_dbg_Context{} (all its variables are checked) |
 */
function fl_debug() = fl_dbg_dimensions()
  || fl_dbg_color()
  || fl_dbg_symbols()
  || fl_dbg_labels()
  || (is_undef($dbg_Components) ? false : len($dbg_Components)>0 && $dbg_Components[0]!="none")
  || fl_dbg_assert();

//**** Engine name management *************************************************

/*!
 * True if the «type» engine is a sub domain of «engine».
 *
 * Example: if «type» has the fl_engine() attribute set to "jack/barrel", the
 * following code
 *
 *     fl_chkEngineDomain(type,"jack")
 *
 * will return true.
 */
function fl_chkEngineDomain(type,engine)  = fl_substr(fl_engine(type),len=len(engine))==engine;
//! Engine name constructor.
function fl_Engine(engine,domain)         =
  assert(is_string(engine))
  assert(is_string(domain))
  domain ? str(domain,"/",engine) : engine;

