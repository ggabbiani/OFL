# Automatic topology check (proposal)

Status: **proposal**, not implemented. Open decisions are listed in
[Open questions](#open-questions).

## Goal

Catch geometry errors that the current tests can't see: zero thickness
membranes closing pass-through holes and spurious tunnels, both caused by
nearly coplanar faces (see [Coplanar faces and $FL_EPSILON](foundation/epsilon.md)).

These errors are invisible in a visual check and don't break any test run,
yet during the $FL_EPSILON conversion a manual check found two of them:

| Object                       | Expected genus | Rendered genus | Cause                          |
| ---------------------------- | -------------- | -------------- | ------------------------------ |
| magnet M3_CS_D10x2           | 1              | 0              | membrane closing the screw hole |
| MCX jack (internal model)    | 1              | 11             | 10 spurious tunnels            |

Without an automatic check, any future change can silently reintroduce a
coplanar face.

## How it works

For each test (or preset) declaring expected values:

1. render the model with OpenSCAD nightly (Manifold backend) and export it to
   OFF (OFF keeps vertex indices, STL would require merging vertices by
   coordinates);
2. compute from the mesh:
    - **shells**: number of separate parts;
    - **genus**: number of pass-through holes, from the Euler characteristic
      `χ = V − E + F` as `genus = (2·shells − χ) / 2`;
    - **validity**: every edge shared by exactly two faces;
3. compare with the expected values: any difference fails the test (✘).

## Open questions

1. **Where to declare the expected values**
    - in the test `.conf`, as a variable like the other make-test.py
      parameters (ex. `TEST_TOPOLOGY="genus=1 shells=1"`): simple, but one
      value for the whole test;
    - in the `.json` presets, one entry per preset: more precise (ex. spacer
      "bare" has genus 0, "screw" genus 1), but needs a key ignored by
      OpenSCAD.
2. **Which verbs to render.** A test render includes axes, bounding boxes,
   labels and symbols, polluting the topology. The check must force only the
   physical verbs (FL_ADD, or FL_DRILL/FL_CUTOUT subtracted from a panel) with
   every debug symbol off.
3. **Cost.** Manifold is fast on simple parts, slow on threads (camera-mount)
   and complex NopSCADlib models (PCBs). Proposed: opt-in (only tests
   declaring expected values) **and** a separate make target (ex.
   `make tests/topology`), outside the normal `runs`.
4. **OpenSCAD nightly dependency.** Tests normally run with the stable
   release, whose CGAL backend doesn't show the problem. The nightly path
   must be configurable, and the check skipped with a warning when missing.
5. **What else to measure.** The genus doesn't see everything: a blind
   pocket made $FL_EPSILON shallower keeps its topology. A check on the Z
   levels of the mesh would catch it, but is fragile: proposed to leave it to
   manual verification.

## Effort

- `bin/topology.py`: OFF parser plus shells, genus and edge checks (already
  prototyped during the $FL_EPSILON conversion), plus the nightly invocation;
- a make rule and a variable for the nightly path;
- expected values on the tests with holes and countersinks to start with:
  t-nut, magnets, countersinks, spacer, knurl nuts, DIN rails, jacks.
