# package foundation/test-engine {#package-foundationtest-engine}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[foundation/test-engine] --o|include| A2[foundation/core]
```

Helpers for the per-verb geometry check run by bin/make-test.py.

A test of a package whose objects declare their supported verbs (see
[fl_supportedVerbs()](core.md#function-fl_supportedVerbs)) echoes the verbs to be checked through
[fl_test_echoSupportedVerbs{}](#module-fl_test_echoSupportedVerbs) and passes [fl_test_selectedVerbs()](#function-fl_test_selectedVerbs) to the
objects:

    use <../../lib/OFL/foundation/test-engine.scad>
    ...
    fl_test_echoSupportedVerbs([object]);
    fl_xxx(fl_test_selectedVerbs(object),object,...);

Used interactively, the test behaves as usual: the verbs are selected
through the customizer ($FL_* runtime attributes). make-test.py then
executes each echoed verb alone, setting $test_verb from the command line,
and checks it produces geometry: $test_verb is library internal, meant for
OFL developers only.

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Functions {#Functions}

---

### function fl_test_selectedVerbs {#function-fl_test_selectedVerbs}

__Syntax:__

```text
fl_test_selectedVerbs(object,supported)
```

Supported verbs of «object» currently selected, to be passed to the object
itself. Who selects them depends on $test_verb:

- **undefined** (normal usage, the only one to be considered by library
  users): same as [fl_selectedVerbs()](core.md#function-fl_selectedVerbs), the verbs supported by the object
  plus FL_AXES whose runtime attribute ($FL_ADD, $FL_DRILL…) is not "OFF".
  The selection is made by the user through the customizer;
- **set** (library internal, for OFL developers only): just the supported
  verb named by $test_verb, set by bin/make-test.py from the command line
  during the per-verb geometry check. An object not supporting that verb
  receives an empty list, since in tests with many objects the checked verb
  can be supported by some of them only.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name       | Context   | Description                                    |
| ---------- | --------- | ---------------------------------------------- |
| $test_verb | Parameter | verb under per-verb geometry check, if any     |
|            | Root      | see [fl_selectedVerbs()](core.md#function-fl_selectedVerbs)                         |


__Parameters:__

__supported__  
replaces the object supported verbs (ex. modules not managing objects)


## Modules {#Modules}

---

### module fl_test_echoSupportedVerbs {#module-fl_test_echoSupportedVerbs}

__Syntax:__

    fl_test_echoSupportedVerbs(objects,supported)

Echoes for bin/make-test.py the verbs supported by at least one of
«objects»: each of them is executed alone, checking it produces geometry.
Meant for OFL tests only, it has no effect on the model.


__Parameters:__

__objects__  
list of objects

__supported__  
replaces the objects supported verbs (ex. modules not managing objects)


