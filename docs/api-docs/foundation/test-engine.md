# package foundation/test-engine

## Dependencies

```mermaid
graph LR
    A1[foundation/test-engine] --o|include| A2[foundation/core]
```

Helpers for the per-verb geometry check run by bin/make-test.py.

A test of a package whose objects declare their supported verbs (see
[fl_supportedVerbs()](core.md#function-fl_supportedverbs)) echoes the verbs to be checked through
[fl_test_supported{}](#module-fl_test_supported) and passes [fl_test_verbs()](#function-fl_test_verbs) to the objects:

    use <../../lib/OFL/foundation/test-engine.scad>
    ...
    fl_test_supported([object]);
    fl_xxx(fl_test_verbs(object),object,...);

make-test.py then executes each echoed verb alone, setting $test_verb from
the command line, and checks it produces geometry.

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Functions

---

### function fl_test_verbs

__Syntax:__

```text
fl_test_verbs(object,supported)
```

Verbs to be passed to «object»: when $test_verb is set (by make-test.py
only) just that one, otherwise the supported ones (see [fl_supportedVerbs()](core.md#function-fl_supportedverbs))
plus FL_AXES, always implemented by the library and enabled through the
customizer.


__Parameters:__

__supported__  
replaces the object supported verbs (ex. modules not managing objects)


## Modules

---

### module fl_test_supported

__Syntax:__

    fl_test_supported(objects,supported)

Echoes for make-test.py the verbs supported by at least one of «objects»:
each of them is executed alone, checking it produces geometry.


__Parameters:__

__objects__  
list of objects

__supported__  
replaces the objects supported verbs (ex. modules not managing objects)


