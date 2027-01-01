# TODOs

## General TODOs

- [X] implement module fl_frame() for 3d frames;
- [X] remove fl_director() and fl_rotor() properties. In place of them use
  default native coordinate system [+Z,+X];
- [X] knurl nuts FL_DRILL: single nominal hole through the ±Z thickness plus
  the insert housing (two cylinders in place of three). The housing now always
  exceeds the entry face by $FL_EPSILON (it was coplanar with a +Z thickness,
  giving invalid meshes on OpenSCAD nightly) and is exactly as deep as the
  insert (it was $FL_EPSILON deeper without a -Z thickness, against the rules
  of docs/foundation/epsilon.md);
- [X] artifacts/t-nut.scad: when the nut is as high as its knurl nut, the
  insert hole crosses both faces (a 0.01 mm lip was left on the insert side);
- [X] bugfix version (4.1.1) released with the knurl nuts FL_DRILL and t-nut
  fixes above;
- [X] third-party libraries: versions in use listed in lib/ext/versions.json and
  compared with upstream by bin/check-ext.py. A weekly workflow
  (.github/workflows/ext-libs.yml) opens an issue for each outdated library;
- [X] third-party libraries updated: NopSCADlib v21.48.0 (its new No8_cs screw
  is part of FL_SCREW_SPECS_INV) and scad-utils commit 26f8c2c. Added the
  NopSCADlib STL file missing from the repository because of a wrong ignore
  rule;

## v4.0.0 TODOs

- [X] foundation/unsafe_defs.scad should be used only when code is NOT mixed
  with external libraries
- [X] re-implement FL_AXES verb
- [X] detect all the 'objects' instantiating fl_director() and fl_rotor() and
  check their client modules for the new local coordinate system settings
- [X] foundation/components.scad: added fl_Component() constructor. Modified
  component data record removing the cut direction ($comp_cutdir) and updated
  fl_comp_Context() consequently.
- [X] foundation/3d.scad: renamed as 3d-engine.scad. Simplified fl_direction()
  signature after the two type properties (director/rotor) are now defaulted to
  the local coordinate  systems that is always defined as [+Z,+X].
- [X] foundation/defs.scad: added FL_SYMBOLS. Added a new general property
  fl_cutout() defining the available cut-out directions for a generic type.
- [X] foundation/defs.scad: renamed as foundation/core.scad
- [X] global change: moved the FL_AXES implementation directly on the module
  engine APIs.
- [X] foundation/limits.scad: added for recommended settings/limits for 3d
  printing properties (values taken from [Knowledge base |
  Hubs](https://www.hubs.com/knowledge-base/))
- [X] foundation/mngm.scad: implementation of FL_SYMBOLS in fl_manage().
  Simplified fl_manage() signature after the removal of the [director,rotor]
  couple, substitute by the native  coordinate system defaulted as [+Z,+X]
- [X] foundation/symbol.scad: moved definitions inside foundation/defs.scad
- [X] foundation/type_trait.scad: updated function fl_tt_isComponent() to the
  new record format used for components.
- [X] artifacts/box.scad: modified signature for module fl_box(), implemented
  FL_LAYOUT verb and defined a variable context to be passed to children
- [X] artifacts/t-nut.scad: added a T-nut engine.
- [X] artifacts/t-nut.scad: add a dictionary of predefined sizes aligned with
  [NopSCADlib](https://github.com/nophead/NopSCADlib) definitions (M3,M4,M5,M6)
- [X] examples/camera-mount.scad: camera mount for D-Link DCS 932L into
  SnapMaker 2.0 enclosure
- [X] examples/rpi4-box: extend the auto adaptive box engine to the new Khadas
  VIM1 pcb. Example renamed into examples/sbc-box.scad
- [X] tests/artifacts/box-test.scad: aligned with changes on artifacts/box.scad
- [X] tests/artifacts/tnut-test.scad: first implementation
- [X] vitamins/countersinks.scad: added «tolerance» parameter to module
  fl_countersink()
- [X] global: added proper property fl_cutout() settings to all the types
  actually implementing the FL_CUTOUT verb
- [X] global: implemented a 'debug context' based on a set of special variables
  with the target of modify the API verb implementation;
- [X] engine parameter standardization:
        engine_stub(verbs=FL_ADD,this,...,octant,direction);
- [X] tests: implement an automatic test generator mechanism able to
  standardize, where possible, the customizer parameters
- [X] tests: tests executions now under GNU Make (removed old bin/test.sh,
  replaced by its 'python' version to be more cross-platform executable)
- [X] tests: 'make' driven test generation and execution, now independent from
  root
- [X] documentation: 'make' driven documentation and picture generation, now
  independent from root
- [X] tests: make them available on all supported platform
- [X] global: implement an automatic documentation picture generator mechanism
- [X] vitamins/generic.scad: new generic vitamins with no-op FL_ADD semantic but
  fully programmable FL_CUTOUT implementation. This module has been used for
  implementing proper  component cutout on complex PCBs.
- [X] test/vitamins/generic.scad: first implementation
- [X] include third libraries into the distribution
- [X] some package rename adhering the architectural documentation
- [X] general Makefile implementing documents/pictures/example generation
- [X] moved library sources into a single top level directory, same for tests
  and examples
- [X] removed obsolete drawio library
- [X] rewrite sata library with dxf
- [X] fixed .dxf file warnings during OpenSCAD loading
- [X] improved object positioning by fl_octant() extension now managing also
  'undef' dimensional translations
- [X] all OFL base shapes but fl_cube() are centered to the origin: now
  fl_cube() is centered by default as well
- [X] standardize the common api parameter syntax
- [X] removed the obsolete $fl_debug;
- [X] modified fl_error{} signature;
- [X] fixed z-offset on sata connector symbols;
- [X] fixed regression in hds while showing sata debug symbols;
- [X] modify sata and hd signatures for debug symbol handling in place of show
  connectors parameter;
- [X] fixed fl_connect() to manage parent «octant» and «direction» parameters;
- [X] function fl_dbg_assert() used in place of fl_debug();
- [X] renamed foundation/profile.scad into artifacts/profiles-engine.scad;
- [X] renamed foundation/type_trait.scad into foundation/traits-engine.scad;
- [X] implemented FL_CUTOUT in hds and sata packages;
- [X] reviewed and applied where possible the new polymorph engine for rewriting
  and subtyping all the existing modules.
- [X] integrate also the examples in tests;
- [X] fixed z-fighting bug in fl_ellipticArc{} and fl_arc{};
- [X] apply the FL_CUTOUT 'manifest'
- [X] implement everywhere the multi-verb global parameters (ex.
  fl_parm_tolerance() and fl_parm_thickness())
- [X] differentiate documentation by release
- [X] fully wrap the NopSCADlib screw library
- [X] renamed knut_nut-test.{conf,json,scad} into knut_nuts-test.{conf,json,scad}
- [X] unify dictionary search: for list fl_list_filter(), for vitamins fl_«name
  space»_find/select() (see fl_pcb_select()). Eliminate fl_«name
  space»_search(). Involved libraries (not exhaustive list):
  - countersinks
  - screw (after wrapper setup)
- [X] move vitamins dictionaries into inventories (dictionaries should be used
  only in generic libraries): all the FL_«name space»_DICT and
  FL_«name space»_INVENTORY constants in artifacts and vitamins renamed as
  FL_«name space»_INV, «dictionary» parameters in fl_cs_select() and
  fl_tnut_select() renamed as «inventory», fl_knut_spiralDict(),
  fl_knut_linearDict() and fl_knut_dict() renamed as fl_knut_spiralInv(),
  fl_knut_linearInv() and fl_knut_inv(), fl_ScrewInventory() renamed as
  fl_ScrewInv(). Data model and naming conventions documented in
  docs/foundation/README.md.
- [X] realigned the foundation APIs to the data model (see
  docs/foundation/README.md):
  - fl_dict_names() and fl_dict_search() replaced by the inventory APIs
    fl_inv_names() and fl_inv_lookup(), the latter returning a single object
    (or undef) instead of a list
  - new inventory constructor fl_Inventory() verifying names presence and
    uniqueness, applied to all the package inventories of OFL objects
    (FL_SCREW_SPECS_INV and FL_DIN_RAIL_INV excluded)
  - added the missing 'name' property to the objects of the t-nut,
    t-profiles, iec, usbs, sata, jacks, sd and switch inventories; fl_TNut()
    and fl_tsp_CrossSection() accept an optional name
  - fl_dict_organize() renamed as fl_list_organize()
  - fl_get() and fl_optional() kept as object getters: fl_optional() now
    evaluates function literal values like fl_get()
  - vitamins/countersinks.scad: fixed missing type-engine.scad dependency
- [X] add constructors to spacer and pcb_holder libraries
- [X] new artifact: fl_pcb_frame adapting a pcb to holes in order to be later
  mounted on standard pcb holder
- [X] implemented PCB frames as PCB proxies
- [X] review and apply everywhere the new generalized cutout algorithm. Use
  vitamins/{ethers,heatsink,usbs}.scad as implementation example/reference.
- [X] implemented new PCB component filtering.
- [X] fixed documentation generation under Ubuntu
- [X] fixed regression after the generic cutout algorithm implementation in pcb
  engine
- [X] setup a 3rdy part application template: examples/app-template.scad, a
  multi-part project (plates as application objects, spacers, screws) with a
  customizer MODE (dev/test/print) and PART (all or single part) selection
- [X] added Snap-fit joints
- [X] added 'point' symbol
- [X] added fl_2d_closest() algorithm
- [X] applied fl_2d_closest() algorithm during symbol and label debugging (see fl_bentPlate{})
- [X] added dimension line management
- [X] fixed bug in fl_2d_closest() algorithm (see artifacts/joints.scad)
- [X] added fl_Layout() constructor for fl_layout{}: «layout» is now its second
  positional parameter, «axis», «gap» and «types» must be passed by name;
- [X] added fl_Object() constructor helper in new package 'type-engine;
- [X] applied Makefile function make-picture and check-picture in all picture related targets;
- [X] modified library tree moving NopSCADlib, Round-Anything and scad-utils into lib/ext/;
- [X] fixed fl_spacer() heterogeneous behavior in the FL_DRILL implementation
  depending on the knut property;
- [X] artifacts/caddy.scad: the caddy is now an object built by its own
  constructor fl_Caddy() (walls thickness, faces, tolerance and fillet are
  object properties), fl_caddy{} receives it as «this». Its supported verbs
  derive from the medium ones (FL_CUTOUT, FL_DRILL, FL_LAYOUT and FL_MOUNT
  only when the medium supports them), so the medium must declare its
  supported verbs. The missing
  constructor was the root cause of the positioning regression introduced by
  98b962c1;
- [X] docs/writing-tests.md: guide for implementers on how to prepare a new test
  for the suite (skeletons, .conf variables, TEST_CASE presets, per-verb
  geometry check, must-fail tests, make targets and result files);
- [X] vitamins/psus.scad: implemented FL_CUTOUT following the cutout manifesto
  (see tests/foundation/cutout_manifesto-test.scad): terminal block section
  along -Y;
- [X] runtime context harmonization: every parameter still duplicating a
  parameter context variable ($fl_thickness, $fl_clearance, $fl_tolerance…)
  must be replaced by the context variable itself (ex. «thick»,
  «cut_thick», «cut_tolerance», «cut_clearance» parameters). Prerequisite
  for the 4.0.0 release, to be faced as a dedicated part of the API review.
  Done so far: psus (FL_DRILL/FL_MOUNT «thick» replaced by $fl_thickness),
  switch, sd, trimpot, usbs, pin_headers («cut_thick», «cut_tolerance»),
  pcbs (fl_pcb{}, fl_pcb_adapter{}, fl_pcb_frame{} «thick» and
  «cut_tolerance»), fans («thick»), knurl_nuts («dri_thick»), screw
  (fl_screw_holes{} «tolerance»), spacer and pcb_holder («thick»), t-nut
  («dri_thick»), joints («cut_clearance»). Geometric thicknesses of the
  object itself stay parameters (box, fl_Caddy(), DIN profiles, profiles
  engine). **NOTE:** OpenSCAD ignores unknown
  parameters with just a warning, only for the code actually executed, so
  every caller must be checked statically.
  Rules in docs/foundation/runtime-contexts.md: every module/function
  documents the runtime contexts used through a | Name | Context |
  Description | table (Root, Parameter or Children). To be done package by
  package, together with the parameters replacement:
  - [X] context tables in every module/function (foundation, vitamins,
    artifacts);
  - [X] prefix children context variables not following the
    $<namespace>_<attribute> convention: fl_punch{} ($punch_object),
    fl_generic_vloop{} ($_has_axes_ and $_verbs_ replaced by local
    variables),
    fl_layout{} ($lay_i, $lay_first, $lay_last, $lay_item, $lay_len,
    $lay_bbox, $lay_size), fl_bend{} ($bend_sheet, $bend_size, $bend_fid,
    $bend_A…$bend_P), fl_connect{} ($conn_child, $conn_parent),
    fl_comp_Context{} ($comp_hostCutdirs);
  - [X] parameter context access: the variables are only set by callers
    ($fl_thickness, $fl_clearance, $fl_tolerance) and only read through
    their getters (fl_thickness(), fl_tolerance(), fl_clearance() or the
    canonical forms), see docs/foundation/runtime-contexts.md. Direct
    reads converted in foundation, vitamins and artifacts (only the getters
    in core.scad read the variables). fl_magnet{} unused [xy,z] tolerance
    form dropped in favour of fl_tolerance(+X) and fl_tolerance(+Z);
  - [X] parameter context getters naming: thickness, tolerance and
    clearance harmonized with the same canonical getter + helper pair.
    fl_parm_thickness(), fl_parm_tolerance(), fl_parm_clearance() renamed
    into fl_canonicalThickness(), fl_canonicalTolerance(),
    fl_canonicalClearance(); fl_thickness(axis) stays as helper, new
    fl_tolerance(axis) and fl_clearance(axis) helpers return the canonical
    scalar ignoring «axis» (if a parameter becomes geometric, only its helper
    changes). All helpers default to 0, while fl_canonicalClearance() keeps
    «undef» (unset clearance means NopSCADlib clearance for screw holes). The
    unused fl_tolerance(type,value) property accessor was removed;
  - [X] multi-verb parameter values removed (fl_parm_MultiVerb() and
    fl_parm_multiverb()): parameter context values no longer depend on the
    verb, so they can be read anywhere through fl_parm_clearance(),
    fl_parm_tolerance() and fl_parm_thickness(). Same result is obtained by
    one call per verb with its own parameter context;
  - [X] «this» is the namespace of the verb management engines: fl_vloop{}
    and fl_2d_vloop{} set $this_verb and $this_modifier in place of $verb
    and $modifier, no longer set by fl_generic_vmanage{} either;
  - [X] classify the global special variables not being verb attributes:
    $FL_RENDER and $FL_PRINT_TECH (ex $fl_print_tech) are Root context
    global settings, $dbg_* flags form the Debug context, traces
    (fl_trace{}, fl_trace(), $FL_TRACES) removed, $fl_filament,
    $fl_polyround and $fl_ignore_unsupported_verbs stay parameters;
  - [X] the box is now an object built by its own constructor fl_Box()
    (sizes, sheet thickness, radius, fillet and fastenings are object
    properties), fl_box{} receives it as «this» and is managed by
    fl_vmanage{} (BREAKING). «tolerance» (gap between upper and lower parts)
    replaced by $fl_clearance (default 0.3 kept), read by fl_box{} and not
    by the constructor: bounding box and payload depending on it are
    function literals, evaluated when retrieved.
    «thick» stays a parameter: it is the sheet thickness of the box itself,
    with a meaning different from $fl_thickness;
  - [X] fl_Caddy() «tolerance» property replaced by $fl_clearance (default
    FL_CAD_CLEARANCE=fl_JNgauge), read by fl_caddy{} and not by the
    constructor: bounding box and payload are function literals.
    fl_cad_tolerance() and $cad_tolerance children variable removed, children
    read $fl_clearance as passed to fl_caddy{}. $cad_thick removed too, being
    the same value passed to children as $fl_thickness (BREAKING);
  - [X] parameters intentionally kept: fl_tnut{} «tolerance» (double
    meaning [nut,hole], harmonizing it would mean reducing it to a scalar,
    see its documentation and the fl_tnut{} item in the future TODOs),
    fl_holes{} «thick» and «tolerance» (explicit parameters of a foundation
    engine). Leftover commented $fl_tolerance in
    fl_heatsink{} FL_CUTOUT removed;
- [X] foundation/core.scad: fl_modifier{} never applies the verb attributes
  reset: the $FL_<verb> assignments are inside an «if (reset) {…}» block,
  whose scope doesn't reach the following children(). The reset is wrong by
  design too (it would propagate one verb modifier to all the verbs of the
  sub-components), so it will be removed instead of fixed:
  - [X] «reset» parameter and its dead block removed from fl_modifier{},
    reduced to the modifier character application (BREAKING, no rendering
    change since the reset never worked);
  - [X] every verb branch drawing through other OFL modules sets explicitly
    the attribute of the verbs they execute to the one of the triggering
    verb, ex. `fl_bb_add(bbox,$FL_ADD=$FL_BBOX)` (as in fl_caddy{} and
    fl_box{}). Primitives inside a verb must follow the modifier of the verb
    itself, so they are never replaced by OpenSCAD native ones. Applied to
    44 fl_bb_add() calls in FL_BBOX, FL_FOOTPRINT and FL_PAYLOAD branches
    (library and examples), to the fl_ether{} footprint used by FL_CUTOUT
    and FL_FOOTPRINT, and to the FL_BBOX primitives of the profiles engine,
    fl_2d_frame{} and fl_90DegFillet{}. Before, with $FL_ADD="OFF" those
    branches drew nothing;
- [X] tests/artifacts/din_rails_mount-test.scad deleted (orphan test
  without .conf);
- [X] tests: the parameter context variables ($fl_clearance, $fl_tolerance,
  $fl_thickness) exposed in the default TAB_PARAMETERS (tests/defaults.conf)
  in string form ("undef", scalar or semi-axis list like "-z=2, ±x=1")
  converted by the getters through the new fl_parm_parse(). Tests needing
  different default values override TAB_PARAMETERS; the test specific
  duplicates removed (countersinks, heatsink, screw, util, din_rails and
  jack: CO_T, TOLERANCE and CO_TOLERANCE replaced in presets too);
- [X] vitamins/screw.scad: fl_screw{} passed fl_canonicalThickness() (full
  semi-axis list) as «thickness» to fl_screw_AssemblyStack(), expecting a
  scalar material thickness: now fl_thickness(-Z), consistent with the
  FL_ASSEMBLY layout. fl_screw_AssemblyStack() stays a pure function, since
  the constructor must not depend on runtime contexts. Fixed also
  fl_Screw() ignoring «thickness», washers and nut: «longer_than» defaulted
  to 0, so the shortest screw was always chosen. «longer_than» now defaults
  to undef (in fl_opt_Screw() and fl_ScrewInv() too) and, without any
  length constraint, the shaft is the shortest commercial length covering
  the whole assembly stack (ex. fl_pcb_frame{} FL_MOUNT screws);
- [X] FL_EPS replaced by $FL_EPSILON: FL_EPS is 0
  in render, leaving coplanar faces in boolean operations. Mathematically
  well defined, they can become only nearly coplanar because of floating
  point calculations, with results depending on the geometry engine (ex.
  OpenSCAD nightly with Manifold leaving a membrane in the M4-M6 t-nut
  holes). $FL_EPSILON is a Root context global setting (0.01) valid in
  both preview and render, solving also the z-fighting: FL_EPS, FL_EPSx2,
  EPS and EPSx2 are DEPRECATED.
  - [X] $FL_EPSILON defined, FL_EPS and derived declared deprecated;
  - [X] artifacts/t-nut.scad: holes, knurl nut drill and guide cylinder;
    the countersink was removed instead (see the t-nut item below);
  - [X] census of the remaining EPS uses, each one falling in one of three
    cases (see the Migration section of docs/foundation/epsilon.md):
    composition with touching faces (→ $FL_EPSILON overlap), comparison of
    a mathematically null quantity with 0 (→ < $FL_EPSILON), anything else
    (→ removed, render unchanged);
    - [X] comparisons: fl_quadraticSolve(), "≅" operator of
      fl_list_ValueFilter() and fl_list_PropertyFilter() (assert always
      failing in render);
    - [X] removed from data: knurl nuts bounding boxes, plug/socket
      placement matrices «Mpd» (vitamins/sata-adapters.scad,
      vitamins/hds.scad), SATA data plug size (the pass-through overlap
      moved into the plug holes);
    - [X] removed from dimensions and cutout tolerances: chips, ethers,
      fans, hdmi, heatsinks, jacks, magnets footprint, pcbs, psus, screw
      track, t-profiles footprint;
    - [X] removed from display: fl_bb_add() «auto» parameter (BREAKING),
      FL_BBOX of fl_frame and spacer, hole symbols;
    - [X] overlaps: foundation/hole-engine.scad fl_holes{}, «tolerance»
      default 0 (still acting on both diameter and length), $FL_EPSILON
      exceeding the entry face and, for pass-through holes (no explicit
      depth), the exit face too; examples/snapmaker/spool-holder.scad side
      holes declared pass-through accordingly;
    - [X] overlaps: knurl nut drill (pass-through, nominal holes
      compenetrating the carving), screw FL_DRILL (entry face only: callers
      drilling pass-through holes provide a screw longer by $FL_EPSILON,
      as fl_screw_holes{} and tests/foundation/polymorphic-test.scad do);
    - [X] overlaps: countersinks FL_DRILL (compenetrating the countersink,
      exceeding the opposite face), countersinks in artifacts/box.scad and
      vitamins/magnets.scad (generic fl_new_cutout() of the section along
      +Z), magnets internal model and screw drills (pass-through: the
      screw hole of the countersunk magnets was closed by a membrane);
    - [X] overlaps: spacer hole, DIN rail punches, PSU drills (FL_EPS
      removed from the mount screw position), PCB pin header drills, IEC
      cutout;
    - [X] overlaps: vitamin internal models (jacks, heatsinks); the MCX
      jack render had 10 spurious tunnels (genus 11 instead of 1);
    - [X] the remaining EPS uses in examples/;
  - [X] countersinks (artifacts/box.scad, vitamins/magnets.scad): shifting
    them outward by $FL_EPSILON would reduce their depth, the overlap can be
    a generic fl_new_cutout() of the head section along +Z, $FL_EPSILON
    thick, leaving the countersink geometry untouched;
  - [X] docs/foundation/epsilon.md: problem, rules, patterns, verification
    and migration documented;
  - [X] the EPS uses in the tests converted as well; FL_EPS, FL_EPSx2, EPS
    and EPSx2 removed (BREAKING), together with $FL_RENDER (its only use was
    disabling the FL_EPS preview correction) from library, test templates,
    test and example presets;
- [X] artifacts/t-nut.scad: countersink removed (BREAKING), being on the
  side opposite to the screw head foreseen by FL_MOUNT (the screw passes
  through the fixed object into the nut), never used and always the ISO M3
  one whatever the screw. «tolerance» reduced to [nut,hole] (scalar x
  meaning [x,x]);
- [X] removed the 'verbs: not declared' noise: bin/make-test.py flags only
  tests exposing verbs in the customizer (non empty TAB_Verbs), the ones
  building their verb list by hand were moved to test-engine (gaining the
  per-verb check);
- [X] restored knurl_nuts_select-test, whose hand-written code was lost in
  eb08813e (heredoc-based .conf files): its code moved into the .conf
  (nogui template) and the test added to the suite;
- [X] customizer drop-down lists mixing strings and numbers: since the
  customizer rework (openscad#3755, see openscad#4885) OpenSCAD nightly types
  each list item on its own (numeric-looking items become numbers), while
  2021.01 follows the type of the default value. spacer-test SCREW_SIZE
  (string default, failing in fl_atof() on nightly) now uses a numeric default
  and list, with "no screw" as label of the 0 sentinel. The only other mixed
  lists ([XYZ]_PLACE in tests/defaults.conf) are read through fl_parm_Octant()
  and fl_parm_Quadrant(), accepting both forms; fl_parm_Octant() now asserts
  the values like fl_parm_Quadrant() does;
- [X] docker: update ODOX_VERSION (docker/{fedora,ubuntu}/Dockerfile, now
  1.4.0) to the latest orthodocs stable (2.0.2), required by the
  '--heading-ids explicit' option in docs/api-docs/Makefile (1664ce31): the
  CI 'all' target would fail at api-docs/all otherwise. ODOX_VERSION bumped
  to 2.0.2 in both Dockerfiles (fedora keeps the fc44 rpm, the only one
  released);
- [X] foundation/core.scad: deprecated verb FL_HOLDERS and its $FL_HOLDERS
  attribute removed (BREAKING), no module implemented it;
- [X] docs/migration-4.0.md: migration guide from 3.x (removed names and their
  alternatives, changed parameters and behaviors) and summary of the additions;

## future TODOs

- [X] installation notes (docs/README.md, «Install»): added the `make lib` step,
  downloading the STLs of the spiral knurl nuts, not distributed with the
  library for copyright reasons;
- [ ] printing technology limits (foundation/limits.scad) are defined only
  for FDM and SLS: fl_techLimit() fails with the other FL_TECH_* (offered
  also by the snapmaker examples customizer). Either add the missing data
  or restrict the technologies;
- [ ] rethink the whole fl_tnut{} engine (postponed after 4.0.0), including its
  «tolerance» parameter with double meaning [nut,hole], to be harmonized with
  $fl_tolerance;
- [ ] rename $FL_EPSILON as $ε once non-ASCII identifiers are officially
  supported by default in OpenSCAD (nightly requires
  --enable=unicode-identifiers, 2021.01 doesn't parse them);
- [ ] topology check (genus of the rendered mesh) with OpenSCAD nightly on the
  tests, catching membranes left by coplanar faces: proposal and open
  questions in docs/topology-check.md;
- [ ] add fl_circular_layout{} and cyl_layout{} (from 'super-pipe' project);
- [ ] rename the variables starting with a digit, deprecated by OpenSCAD nightly
  and to be removed in its future releases: 1PIN (vitamins/pcbs.scad,
  pcb_custom-test), 2d_bb, 3d_bb and 3d_section* (artifacts/joints.scad).
  NopSCADlib is affected too;
- [ ] finalize quaternions support;
- [ ] add dimension lines to relevant tests (see artifacts/joints.scad)
- [X] complete DIN rails implementing missing verbs (FL_LAYOUT and FL_MOUNT
  for punched rails, screws passed by the caller as children)
- [X] parameter context: homogeneous canonical forms. $fl_tolerance accepts a
  full semi-axis list like $fl_thickness, for both of them [v] is a shortcut
  for the pair [v,v]. The fl_canonical*() getters keep
  «undef» when the variable is not set and only the helpers apply a default
  (without «axis» they convert the value to scalar). The NopSCADlib clearance
  is the default of the screw package;
- [X] vitamins/magnets.scad: FL_FOOTPRINT tolerance along each semi-axis.
  Rectangular magnets grow by the tolerance on every side as the cylindrical
  ones do (it was half of it along X and Y);
- [X] examples/magnetic-key-holder.scad: the picture test sporadically failed
  because of an empty image, returned by OpenSCAD without any error. Not
  reproducible after a reboot and unrelated to the library: likely video
  memory exhaustion on the local GPU. No change needed: the software rendering
  used by the CI is not affected and can be forced locally through
  «__GLX_VENDOR_LIBRARY_NAME=mesa LIBGL_ALWAYS_SOFTWARE=1»;
- [ ] add fan_guard component to fans;
- [X] add Parameter execution context (for tolerance and thickness): see
  docs/foundation/runtime-contexts.md;
- [ ] insert 2d shape hierarchy into the official documentation;
- [ ] write an application customizer template similar to the one existing for tests;
- [ ] add package with customizer helpers;
- [ ] document Docker build process and more generally developer information;
- [ ] fix transparency issue on FL_AXES;
- [ ] fix bug in fl_sector(): order of generated points must follow the sign of
  the angle;
- [ ] add further extensions from Home Assistant / Google Coral (coral.scad), MeLE Quieter4C Mini PC (mele.scad);
- [ ] concentrate standard parameter check on fl_vmanage();
- [ ] substitute all the assert(false,...) with fl_error{};
- [ ] remove all the fl_modifier($modifier) instances in modules managed through
  fl_vmanage{} since verb attributes are already managed;
- [X] add a global modifier of the main loop establishing when/if ignoring the
  not implemented verb(s): see $fl_ignore_unsupported_verbs;
- [X] supported verbs are mandatory: fl_vmanage{} and fl_2d_vmanage{} reject
  objects not declaring them (see fl_supportedVerbs());
- [ ] replace bipolar getters with fl_new_property();
- [ ] add magnet holders from ('super-pipe' project)
- [ ] optional: move the supported verbs check from fl_vmanage{} into
  fl_generic_vloop{} through a «supported_verbs» parameter, so that modules not
  acting on objects could declare their verbs too. Postponed because of the
  code bloat for a questionable gain outside objects: to be reconsidered only
  if its lack is felt during the vloop to vmanage migration;
- [X] once the verbs-as-data migration is complete, remove fl_verbList():
  scripts use fl_selectedVerbs(), tests fl_test_selectedVerbs();
- [X] bin/bump.py completed, replacing bin/bump.sh (removed): the version comes
  from the git tags only and fl_version() follows it;
- [X] GitHub pre-release created automatically after a bump
  (.github/workflows/prerelease.yml): it waits for the CI of the tagged commit,
  without running the tests again. The pre-release is promoted by hand, and
  only then the 'latest' documentation moves to the new version (docs.yml);
- [ ] "smart" Dependabot: its PRs used only as triggers for an automated
  workflow that applies the new dependency versions, runs the test suites
  and merges without human intervention, raising an alert only when the
  tests fail. Today every PR (pip, docker base images and uv, GitHub
  Actions: see .github/dependabot.yml) is verified by tests.yml but must be
  merged by hand;
