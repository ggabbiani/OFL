# How to create a new test

This guide is for OFL developers adding a test to the suite. It assumes the
Python virtual environment is active (`source .venv/bin/activate`) and that
every command is run from the repository root.

## Quick start

1. Create the test from a skeleton. The name is relative to `tests/`, without
   the `-test` suffix:

    ```bash
    bin/new-test.py -t 3d artifacts/foo
    ```

    This writes `tests/artifacts/foo-test.conf` and generates a working
    `tests/artifacts/foo-test.scad`.

2. Open the `.scad` in OpenSCAD with *Design → Automatic Reload and Preview*.

3. Edit the `.conf` (never the `.scad`), then regenerate the source:

    ```bash
    make -s tests/artifacts/foo-test.scad
    ```

4. Add `foo` to the `T_LIST` variable of `tests/artifacts/Makefile`. A test
   missing from `T_LIST` is never executed by the suite.

5. Run it:

    ```bash
    make -s tests/artifacts/foo-test.echo
    ```

Put the test in the directory matching the package under test: `foundation`,
`vitamins` or `artifacts`.

## Files of a test

| File                   | Edit it? | Contents                                                       |
| ---------------------- | -------- | -------------------------------------------------------------- |
| `foo-test.conf`        | yes      | test configuration and code                                    |
| `foo-test.json`        | yes      | optional Customizer presets, see [Test cases](#test-cases)     |
| `foo-test.scad`        | **no**   | generated from the `.conf`, any change is lost                 |
| `foo-test.echo`        | no       | result of a successful run (a directory when there are test cases) |
| `foo-test-failed.echo` | no       | result of a failed run                                         |
| `foo-test.echo.deps`   | no       | library files used by the test, so that changing one of them triggers a new run |

Commit the `.conf`, the `.json` and the generated `.scad`. The results are
ignored by git.

## Writing the .conf

The `.scad` is produced by filling a template with shell variables, read first
from `tests/defaults.conf` and then from the test `.conf`. Set only what
differs from the defaults.

There are three templates:

| `-t` option | Template              | Use it for                                   |
| ----------- | --------------------- | -------------------------------------------- |
| `3d`        | `template-3d.scad`    | modules producing 3d shapes (default)        |
| `2d`        | `template-2d.scad`    | modules producing 2d shapes                  |
| `nogui`     | `template-nogui.scad` | functions and assertions, without Customizer |

These are the variables usually set by a test:

| Variable                  | Contents                                                              |
| ------------------------- | --------------------------------------------------------------------- |
| `TEST_DESCRIPTION`        | one line description                                                  |
| `TEST_TEMPLATE`           | template file name                                                    |
| `TEST_PROLOGUE`           | `$PROLOGUE_3D`, `$PROLOGUE_2D` or `$PROLOGUE_NOGUI`: defines `octant` and `direction` (3d) or `quadrant` (2d) from the Customizer values |
| `TEST_INCLUDES`           | `include` and `use` statements                                        |
| `TAB_TEST`                | Customizer parameters specific to the test                            |
| `TEST_CODE`               | test code                                                             |
| `TAB_Verbs`               | verb attributes shown in the Customizer                               |
| `TAB_PARAMETERS`          | global settings and parameter context (`$fl_thickness`, `$fl_tolerance`, `$fl_clearance`) |
| `TAB_Placement`           | placement parameters, `$Placement_2D` for 2d tests                    |
| `TEST_TOLERATED_WARNINGS` | `\|` separated warnings accepted by the [per-verb check](#per-verb-geometry-check) |

Multi-line values are quoted heredocs, so OpenSCAD code is copied verbatim and
needs no escaping:

```bash
TEST_CODE=$(cat <<'EOF'
fl_cube(size=SIZE,octant=octant,direction=direction);
EOF
)
```

To see the values actually used, defaults included:

```bash
make -s tests/artifacts/foo-test.vars
```

Things to watch out for:

- **A variable replaces its default entirely.** To change a single verb in
  `TAB_Verbs`, copy the whole block from `tests/defaults.conf` and edit it. To
  remove a tab, set its variable to an empty string (ex. `TAB_Dimensions=""`).
- **Do not mix strings and numbers in a Customizer list.** OpenSCAD 2021.01
  and the nightly builds type the items differently. For numeric choices use a
  numeric default and label the special value:

    ```openscad
    SCREW_SIZE  = 4;  // [0:no screw,2,2.5,3,4,5,6,8]
    ```

- **Parameter context values are strings** in the default `TAB_PARAMETERS`:
  `"undef"` or a scalar and, for `$fl_thickness`, also a semi-axis list like
  `"-z=2, ±x=1"`. See [Runtime contexts](foundation/runtime-contexts.md).

## Test cases

Without a `.json` file the test runs once, with the default parameter values.
To run it with several configurations, save them as Customizer presets in
`foo-test.json`, with names starting with `TEST_CASE`:

```json
{
    "parameterSets": {
        "TEST_CASE-screw": { "SCREW_SIZE": "3", "KNUT_TYPE": "none" },
        "TEST_CASE-bare":  { "SCREW_SIZE": "0", "KNUT_TYPE": "none" }
    },
    "fileFormatVersion": "1"
}
```

Parameters not listed in a preset keep their default value. Keep each preset
on the parameters it is about: a preset repeating all of them must be updated
at every change of the defaults.

Only `TEST_CASE*` presets are test cases. Presets named `fig_*` generate the
pictures used by the documentation and are ignored by the tests.

## Per-verb geometry check

Every verb declared as supported must produce geometry when executed alone.
The suite checks it, provided that the test declares the verbs and lets the
suite select them. Both helpers come from `foundation/test-engine.scad`:

```openscad
fl_test_echoSupportedVerbs([spacer]);
fl_spacer(fl_test_selectedVerbs(spacer),spacer,octant=octant,direction=direction);
```

In OpenSCAD nothing changes: the verbs are still those selected in the
Customizer.

Modules not managing objects have no supported verbs to read, so list them
explicitly:

```openscad
supported = [FL_ADD,FL_BBOX];
fl_test_echoSupportedVerbs(supported=supported);
fl_cube(fl_test_selectedVerbs(supported=supported),size=SIZE,octant=octant,direction=direction);
```

The check runs once per declared verb and per test case. It fails when the
verb produces no geometry, or when OpenSCAD reports an error or a warning not
listed in `TEST_TOLERATED_WARNINGS`.

A test with a `TAB_Verbs` tab that does not declare its verbs is reported as
`verbs: not declared`. Either add the two calls, or set `TAB_Verbs=""` if the
test has no use for the verbs.

## Tests that must fail

To check that OFL rejects a wrong input, name the test `error«n»` (an error is
expected) or `warn«n»` (a warning is expected), as in `tests/error2-test.conf`.
The run succeeds only if OpenSCAD reports an error or a warning; otherwise it stops with
`***UNEXPECTED SUCCESS***`. The per-verb check is skipped.

## Running the tests

| Command                                 | Effect                                            |
| --------------------------------------- | ------------------------------------------------- |
| `make -s tests/artifacts/foo-test.echo` | runs one test, regenerating its `.scad` if needed |
| `make -s tests/artifacts/runs`          | runs the tests of a directory                     |
| `make -s tests/runs`                    | runs the whole suite                              |
| `make -s tests/clean-results`           | deletes the results of `artifacts`, `foundation`, `vitamins` and `tests` |
| `make -s tests/help`                    | lists the available targets                       |

Results that are up to date are not run again. To force a single test, delete
its `.echo` first (`rm -r`, since it can be a directory).

How to read the output:

| Output               | Meaning                                                              |
| -------------------- | -------------------------------------------------------------------- |
| `✔`                  | OpenSCAD succeeded without warnings                                  |
| `✝`                  | OpenSCAD reported an error or a warning: **expected** for `error*` and `warn*` tests |
| `screw bare`         | names of the test cases, green or red instead of `✔` and `✝`         |
| `verbs: FL_ADD …`    | per-verb check, the verbs producing no valid geometry are red        |

## What the tests do not check

A passing test means that OpenSCAD reported no problem and that each declared
verb produced something. It does **not** mean that the shape is right:

- the geometry is not compared with a reference;
- the validity of the mesh is not verified.

Put what can be computed (bounding boxes, sizes, selected items) into
`assert()` calls in `TEST_CODE`, and look at the shape in OpenSCAD. When a
refactoring must leave the geometry unchanged, compare the exported STL files
before and after the change.
