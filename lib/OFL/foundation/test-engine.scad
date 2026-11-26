/*!
 * Helpers for the per-verb geometry check run by bin/make-test.py.
 *
 * A test of a package whose objects declare their supported verbs (see
 * fl_supportedVerbs()) echoes the verbs to be checked through
 * fl_test_supported{} and passes fl_test_verbs() to the objects:
 *
 *     use <../../lib/OFL/foundation/test-engine.scad>
 *     ...
 *     fl_test_supported([object]);
 *     fl_xxx(fl_test_verbs(object),object,...);
 *
 * make-test.py then executes each echoed verb alone, setting $test_verb from
 * the command line, and checks it produces geometry.
 *
 * This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
 *
 * Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

include <core.scad>

/*!
 * Verbs to be passed to «object»: when $test_verb is set (by make-test.py
 * only) just that one, otherwise the supported ones (see fl_supportedVerbs())
 * plus FL_AXES, always implemented by the library and enabled through the
 * customizer.
 */
function fl_test_verbs(
  object,
  //! replaces the object supported verbs (ex. modules not managing objects)
  supported
) = let(
  own = is_undef(supported) ? fl_supportedVerbs(object) : supported
) is_undef($test_verb)
  ? fl_verbList([FL_AXES,each own])
  : [for(v=own) if (fl_split(v)[0]==$test_verb) v];

/*!
 * Echoes for make-test.py the verbs supported by at least one of «objects»:
 * each of them is executed alone, checking it produces geometry.
 */
module fl_test_supported(
  //! list of objects
  objects,
  //! replaces the objects supported verbs (ex. modules not managing objects)
  supported
) let(
  all   = is_undef(supported) ? [for(o=objects) each fl_supportedVerbs(o)] : supported,
  union = [for(i=[0:1:len(all)-1]) if (search([all[i]],all)[0]==i) all[i]]
) echo(TEST_SUPPORTED_VERBS=[for(v=union) fl_split(v)[0]]);
