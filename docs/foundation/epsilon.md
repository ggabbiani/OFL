# Coplanar faces and $FL_EPSILON

Many OFL objects are built with boolean operations: a hole is a cylinder
subtracted from a solid, a boss is a cylinder added onto a plate. Wherever two
of these shapes share a face, the result is fragile. This page explains why,
how OFL avoids the problem through the `$FL_EPSILON` overlap, and the rules for
using it.

## The problem

### Coplanar faces

Take a 3 mm thick plate and subtract a 3 mm tall cylinder starting from its
bottom face. Both cylinder caps lie on the plate faces:

```text
          ┌────┐  ┌────┐
          │    │  │    │   ← plate top face and cylinder top cap: coplanar
          │    │  │    │
          └────┘  └────┘   ← plate bottom face and cylinder bottom cap: coplanar
```

Mathematically the result is well defined: boolean operations on solids are
*regularized*, so a subtraction with exactly coplanar faces leaves a clean
pass-through hole.

In practice the faces are rarely *exactly* coplanar. Vertex coordinates go
through translations, rotations and direction matrices (see fl_direction()),
and floating point arithmetic leaves differences in the order of 1e-15. The
faces end up only *nearly* coplanar, and the result now depends on how the
geometry engine handles them:

| Engine                                        | Typical result on nearly coplanar faces                       |
| --------------------------------------------- | ------------------------------------------------------------- |
| CGAL (OpenSCAD 2021.01, or `--backend=cgal`)  | usually the expected result                                   |
| Manifold (OpenSCAD nightly default backend)   | zero thickness membranes, slivers, the hole is no longer pass-through |
| OpenCSG (preview)                             | *z-fighting*: the two faces flicker on screen                 |

A real case: with OpenSCAD nightly the screw holes of the M4–M6 T-slot nuts
(artifacts/t-nut.scad) were closed by a membrane, while OpenSCAD 2021.01
rendered them correctly.

### Why FL_EPS is not enough

The historical workaround was `FL_EPS` (with `FL_EPSx2` and the unsafe aliases
`EPS` and `EPSx2`): an overlap of 0.01 mm **during preview only**, 0 in
render. It removes the z-fighting, which is a preview problem, but leaves the
coplanar faces exactly where the geometry engine has to deal with them: in
render. For this reason `FL_EPS` and derived names are **deprecated** and will
be removed (see [TODO](https://github.com/ggabbiani/OFL/blob/main/TODO.md)).

## $FL_EPSILON

`$FL_EPSILON` is a [Root context](root-context.md) global setting, defined in
foundation/core.scad:

| Default | Valid in            | Purpose                                                         |
| ------- | ------------------- | --------------------------------------------------------------- |
| 0.01    | preview and render  | overlap separating faces that would otherwise be coplanar       |

Being valid in render too, the overlap solves the boolean problem and, as a
side effect, the preview z-fighting. Like any root context variable it can be
set by the user (ex. a smaller value for very small models).

**NOTE:** the name will become `$ε` once non-ASCII identifiers are supported
by default (OpenSCAD nightly requires `--enable=unicode-identifiers`,
OpenSCAD 2021.01 doesn't parse them).

## Rules

The overlap is a rendering device, never part of the object. The object must
be exactly the same with or without it.

1. **Subtracted shapes exceed the solid only outside of it.** A pass-through
   hole is extended beyond both faces, a blind hole only beyond its entry
   face.
2. **Added shapes compenetrate the solid only inside of it.** A boss sinks
   into the plate, never sticks out of the opposite face.
3. **Never shift a shape when the shift alters a functional dimension.**
   Moving a countersink outward by `$FL_EPSILON` reduces its depth: use an
   extra shape instead (see [Countersink](#countersink)).
4. **Never in data.** `$FL_EPSILON` (as well as `FL_EPS`) must never appear
   in:
    - bounding boxes (fl_bb_corners() and constructor bounding boxes);
    - constructor properties and placement matrices (ex. the plug/socket
      matrices of a connector);
    - functional dimensions such as diameters, depths or default tolerances.

   Data are reused: by placement (octants, layouts), by other objects
   (components, clones), by calculations. An overlap in data becomes a real
   geometry error, shifting or resizing everything relying on it.

## Patterns

The examples use OpenSCAD primitives on a plate of thickness `T`, with the
top face at `z=T`.

### Pass-through hole

The cylinder is `2*$FL_EPSILON` taller than the plate and starts
`$FL_EPSILON` below it, exceeding both faces:

```openscad
difference() {
  cube([20,20,T]);
  translate([10,10,-$FL_EPSILON])
    cylinder(d=d,h=T+2*$FL_EPSILON);
}
```

### Blind hole

A blind hole of depth `D` from the top face exceeds only the entry face: its
bottom stays at the functional depth.

```openscad
difference() {
  cube([20,20,T]);
  translate([10,10,T-D])
    cylinder(d=d,h=D+$FL_EPSILON);
}
```

### Added shape

A boss of height `H` on the top face sinks `$FL_EPSILON` into the plate: its
top stays at `T+H`.

```openscad
union() {
  cube([20,20,T]);
  translate([10,10,T-$FL_EPSILON])
    cylinder(d=6,h=H+$FL_EPSILON);
}
```

### Countersink

A countersink has a functional depth, so it can't be shifted outward (rule 3).
Its head section is instead extruded outside the solid by a generic
fl_new_cutout() along +Z, `$FL_EPSILON` thick, leaving the countersink
geometry untouched:

```openscad
difference() {
  cube([20,20,T]);
  translate([10,10,T]) {
    fl_countersink(type=cs,octant=-Z);
    fl_new_cutout(fl_bb_corners(cs),+Z,$fl_thickness=$FL_EPSILON)
      fl_countersink(type=cs,octant=-Z);
  }
}
```

The same technique applies to any subtracted shape whose depth matters: the
shape stays where it is, an extra extrusion of its section crosses the face.

## Verification

A visual check is not enough: a zero thickness membrane is invisible in the
rendered model. The topology of the rendered mesh is reliable instead.

For a closed mesh made of `shells` separate parts, the Euler characteristic
`χ = V − E + F` gives the total genus, that is the number of pass-through
holes:

```text
genus = (2·shells − χ) / 2
```

A plate with one pass-through hole must have genus 1; a membrane closing it
gives genus 0, spurious tunnels give a higher genus. Every edge of a valid
mesh is shared by exactly two faces.

The check is meaningful with OpenSCAD nightly (Manifold), the engine most
sensitive to nearly coplanar faces. Export to OFF rather than STL: OFF keeps
the vertex indices, while STL vertices must be merged by coordinates,
introducing rounding errors.

## Migration

The existing `FL_EPS`/`EPS` uses are being classified and converted (see
[TODO](https://github.com/ggabbiani/OFL/blob/main/TODO.md)). Each use falls
into one of three cases:

| Use                                                  | Conversion                                                       |
| ---------------------------------------------------- | ---------------------------------------------------------------- |
| composition of shapes with touching faces            | `$FL_EPSILON` overlap, following rules 1–3                       |
| comparison of a mathematically null quantity with 0  | `< $FL_EPSILON` (see [Nearly zero quantities](#nearly-zero-quantities)) |
| anything else: bounding boxes, data, dimensions, cutout tolerances, display | removed (rule 4)                         |

The last case only affects preview: `FL_EPS` is already 0 in render, so
removing it doesn't change any rendered model. The z-fighting it was hiding is
a draft preview artifact, not a geometry error, and disappears with a full
render (F6).

### Nearly zero quantities

Floating point errors don't only affect faces: a quantity that is
mathematically 0 (ex. the discriminant of a tangent line-circle intersection)
is computed as a small non-zero value. Comparisons with 0 must then become
comparisons with `$FL_EPSILON`, valid in render too:

```openscad
// wrong: FL_EPS is 0 in render
if (abs(delta) < FL_EPS) ...
// right
if (abs(delta) < $FL_EPSILON) ...
```

Once all uses are converted, `FL_EPS`, `FL_EPSx2`, `EPS` and `EPSx2` will be
removed together with `$FL_RENDER`, whose only purpose is disabling the
`FL_EPS` preview correction.
