#!/usr/bin/env python3
#
# test execution helper for makefile usage
#
# This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
#
# Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
#
# SPDX-License-Identifier: GPL-3.0-or-later
#

import argparse
import json as jsn
import os
import re
import shutil
import subprocess
import sys
import tempfile

import ofl

from termcolor import colored, cprint

def configuration(conf_file):
  '''test variables: defaults first, then the test overrides (same order used by tests/defaults.mk)'''
  confs = [c for c in (os.path.join(ofl.path,'tests','defaults.conf'),conf_file) if os.path.isfile(c)]
  return ofl.conf_values(*confs) if confs else {}

def arguments(dictionary):
  result      = []
  camera      = args.camera      if args.camera     else dictionary.get('ARG_CAMERA')
  projection  = args.projection  if args.projection else dictionary.get('ARG_PROJECTION')
  if camera:
    result = result + ['--camera', camera]
  if projection:
    result = result + ['--projection', projection]
  return result

def test_cases(lines):
  result = []
  for line in lines:
    match   = re.findall('"TEST_CASE.*":',line)
    if match:
      # just one match for row so we take first occurrence
      # stripping first one (") and last two (":) characters
      result.append(str(match[0])[1:-2])
  return result

def supported_verbs(echo_file):
  '''
  verb names echoed by the test as

      fl_test_echoSupportedVerbs([object]);

  None when the test doesn't echo them
  '''
  for line in ofl.read_lines(echo_file):
    match = re.match(r'^ECHO: TEST_SUPPORTED_VERBS = \[(.*)\]\s*$',line)
    if match:
      return re.findall(r'"([^"]+)"',match.group(1))
  return None

# CSG tree primitives (2d and 3d)
PRIMITIVE = re.compile(r'\b(cube|sphere|cylinder|polyhedron|square|circle|polygon|import|surface|text)\s*\(')

def verb_geometry(scad,verb,preset=None):
  '''
  exports the geometry produced by «verb» alone, returning None when not empty
  or the failure reason otherwise.

  The export is in CSG format, that doesn't need any render (a CGAL render of
  heavy objects like perfboards can take hours): the geometry is considered
  empty when the CSG tree contains no primitive. This is a heuristic check,
  mesh validity is not verified and a primitive used only as subtrahend of a
  difference() is still counted as geometry.

  The test selects the verb through $test_verb (see fl_test_selectedVerbs() in
  foundation/test-engine.scad), the verb runtime attribute is forced to "ON".
  When the TEST_CASE «preset» is passed, the runtime attribute must be forced
  inside a copy of the parameter set: values coming from a parameter set win
  over the -D command line definitions.
  '''
  with tempfile.TemporaryDirectory(dir=args.temp_root) as tmp:
    out   = os.path.join(tmp,'verb.csg')
    parms = []
    if preset:
      # some preset files have duplicated (empty) 'parameterSets' keys left
      # by OpenSCAD: the one holding the actual presets is kept
      def pairs(items):
        d = {}
        for k, v in items:
          if not (k=='parameterSets' and not isinstance(v,dict) and isinstance(d.get(k),dict)):
            d[k] = v
        return d
      with open(json) as f:
        sets = jsn.load(f,object_pairs_hook=pairs)
      values  = dict(sets['parameterSets'][preset],**{'$'+verb:'ON'})
      p_file  = os.path.join(tmp,'preset.json')
      with open(p_file,'w') as f:
        jsn.dump({'parameterSets':{preset:values},'fileFormatVersion':sets.get('fileFormatVersion','1')},f)
      parms = ['-p',p_file,'-P',preset]
    cmd   = [ofl.oscad_cmd,'-o',out]+parms+['-D',f'$test_verb="{verb}"','-D',f'${verb}="ON"',scad]
    ofl.debug("verb check: % s" %cmd)
    result = subprocess.run(cmd,capture_output=True,text=True)
    output = result.stdout+result.stderr
    # warnings and errors first: they usually explain an empty geometry too
    errors = [l for l in output.splitlines()
              if re.match(r'^(WARNING|ERROR): (?!Viewall and autocenter disabled)',l)
              and not (l.startswith('WARNING') and any(t in l for t in tolerated))]
    if errors:
      return '\n'.join(errors)
    if result.returncode!=0:
      return output
    with open(out) as f:
      if not PRIMITIVE.search(f.read()):
        return 'no geometry produced'
  return None

def make_deps(deps_file,target):
  '''
  rewrites the OpenSCAD generated dependency file «deps_file» (option -d) for
  make: the target becomes «target» and an empty rule is added for each
  prerequisite (like gcc -MP), so that a removed or renamed library file
  doesn't break make with 'No rule to make target'
  '''
  if not os.path.isfile(deps_file):
    return
  text  = open(deps_file).read().replace('\\\n',' ')
  deps  = text.split(':',1)[1].split() if ':' in text else []
  with open(deps_file,'w') as f:
    f.write(target+': \\\n\t'+' \\\n\t'.join(deps)+'\n\n')
    for d in deps:
      f.write(d+':\n')

def cat(f_name):
  print(open(f_name, 'r').read())

def prologue(title,case=None):
  if (case):
    print((colored(title+f" [{case}]: ", 'yellow')),end="",flush=True)
  else:
    print((colored(title+": ", 'yellow')),end="",flush=True)

def run(title,test,parms,output,dry_run=False,case=None):
  if not dry_run:
    prologue(title,case=case)
  rc = ofl.openscad(test,parms=parms,echo_f=output,hw=True,dry_run=dry_run)
  return ofl.rc_epilogue(rc) if not dry_run else rc

def remove(p):
  '''removes «p» whatever it is (directory or file), no-op when missing'''
  if os.path.isdir(p) and not os.path.islink(p):
    shutil.rmtree(p)
  elif os.path.lexists(p):
    os.remove(p)

def echo(path,base,error=False):
  return os.path.join(path,base+('.echo' if not error else '-failed.echo'))

parser = argparse.ArgumentParser()
parser.add_argument(      "--must-fail", action='store_true', help = "asserts command failure")
parser.add_argument("-c", "--camera", help = "OpenSCAD camera position")
parser.add_argument("-d", "--dry-run", action='store_true', help = "On screen dump only of the generated dot file")
parser.add_argument("-p", "--projection", help = "(o)rtho or (p)erspective when exporting png")
parser.add_argument("-t", "--temp-root", type=str, help = "Temporary directory path", choices=["/var/tmp","/tmp"],default="/tmp")
parser.add_argument("-v", "--verbosity", type=int, help = "Increase verbosity", choices=[ofl.SILENT,ofl.ERROR,ofl.WARN,ofl.INFO,ofl.DEBUG],default=ofl.ERROR)

parser.add_argument("test", type=str, help="Full test path WITHOUT SUFFIX")

args = parser.parse_args()

ofl.verbosity   = args.verbosity

ofl.info("Camera        : % s" %args.camera)
ofl.info("Projection    : % s" %args.projection)
ofl.info("Dry run       : % s" %args.dry_run)
ofl.info("OSCAD         : % s" %ofl.oscad)
ofl.info("Verbosity     : % s" %args.verbosity)
ofl.info("Failure       : % s" %args.must_fail)

full    = os.path.normpath(args.test)
path    = os.path.dirname(full)
base    = os.path.basename(full)
conf    = os.path.join(path,base+'.conf')
json    = os.path.join(path,base+'.json')
scad    = os.path.join(path,base+'.scad')

ofl.debug("path : % s" %path)
ofl.debug("base : % s" %base)

dictionary  = configuration(conf)
command     = arguments(dictionary)
# warnings tolerated by the per-verb geometry check (see tests/defaults.conf)
tolerated   = [t for t in dictionary.get('TEST_TOLERATED_WARNINGS','').split('|') if t]
cmds    = []
cases   = []
# per-verb check inputs, one for each run: (case, preset name, echo file)
checks  = []

if os.path.isfile(json):
  ofl.debug("JSON file found")
  cases = test_cases(ofl.read_lines(json))
  if cases:
    ofl.debug(str(len(cases))+" TEST CONFIG(s) found")
    for case in cases:
      cmds.append(command+['-p',json]+['-P',case])
  else:
    ofl.debug("NO TEST CONFIG(s) found")
    cmds.append(command)
else:
  ofl.debug("JSON file not found")
  cmds.append(command)

# multi-case results directory: always recreated from scratch, so that
# - its mtime changes at every run (make compares it against the prerequisites)
# - results of TEST_CASEs no longer present in the json file are dropped
if cases and not args.dry_run:
  o_dir = os.path.join(path,base+'.echo')
  remove(o_dir)
  os.mkdir(o_dir)

# exact library dependencies of the test, generated by OpenSCAD during the
# first run and included by tests/defaults.mk: modifying a library file
# triggers the execution of the tests that actually use it
deps = os.path.join(path,base+'.echo.deps')
if cmds and not args.dry_run:
  cmds[0] = cmds[0]+['-d',deps]

for i, cmd in enumerate(cmds):
  if cases:
    case = cases[i][10:]
    o_base = case
    o_dir = os.path.join(path,base+'.echo')
  else:
    case    = None
    o_base  = base
    o_dir   = path

  o_file  = echo(o_dir,o_base)
  checks.append((case,cases[i] if cases else None,o_file))
  result  = ofl.openscad(scad,parms=cmd,echo_f=o_file,hw=True,dry_run=args.dry_run,must_fail=args.must_fail)
  if args.dry_run:
    continue
  if result.returncode==0:
    cprint(f'{case if case else "✔"}', 'green',end=" ")
  else:
    cprint(f'{case if case else "✝"}', 'red',  end=" ")

  # a normal test must succeed, a --must-fail one must fail
  unexpected = (result.returncode==0) if args.must_fail else (result.returncode!=0)
  if unexpected:
    e_file = None
    if (case):
      e_dir = os.path.join(path,base+'-failed.echo')
      remove(e_dir)
      os.rename(o_dir, e_dir)
      e_file = echo(e_dir,o_base)
    else:
      e_file = echo(o_dir,o_base,error=True)
      os.rename(o_file, e_file)
    print("\n")
    if args.must_fail:
      cprint('***UNEXPECTED SUCCESS*** the test was expected to fail (error%/warn% naming)','red')
    cprint(f'{result}', 'red')
    cat(e_file)
    exit(1)

if not args.dry_run:
  make_deps(deps,base+'.echo')

# every verb declared as supported must produce geometry when executed alone:
# done for tests echoing TEST_SUPPORTED_VERBS, once for every TEST_CASE (or
# once with the default parameters when there are no TEST_CASEs)
failed  = []
for case, preset, e_file in (checks if not args.dry_run and not args.must_fail else []):
  verbs = supported_verbs(e_file)
  if not verbs:
    # tests exposing verbs in the customizer (non empty TAB_Verbs) without
    # calling fl_test_echoSupportedVerbs{} (see foundation/test-engine.scad)
    # are flagged, the others (no gui, function only tests) are silent
    if not dictionary.get('TEST_TEMPLATE','').endswith('-nogui.scad') and dictionary.get('TAB_Verbs'):
      cprint(f'verbs{" ["+case+"]" if case else ""}: not declared','yellow',end=" ")
    continue
  cprint(f'verbs{" ["+case+"]" if case else ""}:','yellow',end=" ")
  for verb in verbs:
    reason = verb_geometry(scad,verb,preset)
    cprint(verb,'green' if reason is None else 'red',end=" ")
    if reason is not None:
      failed.append((case,verb,reason))
if failed:
  print("\n")
  for case, verb, reason in failed:
    cprint(f'***{verb}***{" ["+case+"]" if case else ""} declared as supported but executed alone: {reason}','red')
  # like any other failure, the result is renamed as failed: otherwise make
  # would find the target up to date, considering the test passed on next run
  failed_result = os.path.join(path,base+'-failed.echo')
  remove(failed_result)
  os.rename(os.path.join(path,base+'.echo'),failed_result)
  exit(1)

# successful run: drop any stale failure result left by a previous run
# (a file for single-case tests, a directory for multi-case ones)
if not args.dry_run:
  remove(os.path.join(path,base+'-failed.echo'))
