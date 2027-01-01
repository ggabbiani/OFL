#!/usr/bin/env python3
#
# third-party libraries check
#
# This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
#
# Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
#
# SPDX-License-Identifier: GPL-3.0-or-later
#
'''
Checks the third-party libraries distributed in lib/ext against their upstream
repositories.

The versions in use are read from lib/ext/versions.json, to be updated together
with the library files. According to its 'track' value, a library is compared
with:

  tag     the highest upstream version tag (pre-releases are ignored)
  commit  the last commit of the upstream default branch

Exit status: 0 when the check is completed (even with outdated libraries), 1
when a library could not be checked.
'''

import argparse
import json
import os
import re
import subprocess
import sys

from pathlib import Path

VERSIONS = Path(__file__).resolve().parent.parent / 'lib' / 'ext' / 'versions.json'
TAG      = re.compile(r'v?(\d+(?:\.\d+)+)')


def ls_remote(repository, *args):
    '''returns the [hash, ref] pairs of an upstream repository'''
    result = subprocess.run(
        ['git', 'ls-remote', *args, repository],
        capture_output=True, text=True, check=True, timeout=60,
        # fail instead of asking for credentials when the repository is missing
        env={**os.environ, 'GIT_TERMINAL_PROMPT': '0'},
    )
    return [line.split('\t') for line in result.stdout.splitlines()]


def key(tag):
    '''sort key of a version tag, None when «tag» is not a release version'''
    match = TAG.fullmatch(tag)
    return tuple(int(n) for n in match[1].split('.')) if match else None


def latest_tag(repository):
    tags = [ref.removeprefix('refs/tags/') for _, ref in ls_remote(repository, '--tags', '--refs')]
    tags = [tag for tag in tags if key(tag)]
    if not tags:
        raise ValueError('no version tag found')
    return max(tags, key=key)


def latest_commit(repository):
    for commit, ref in ls_remote(repository, '--symref'):
        if ref == 'HEAD' and not commit.startswith('ref:'):
            return commit
    raise ValueError('no HEAD found')


def check(name, lib):
    '''returns the status of a library'''
    repository, track, used = lib['repository'], lib['track'], lib['version']
    if track == 'tag':
        if not key(used):
            raise ValueError(f'invalid version tag {used!r}')
        latest   = latest_tag(repository)
        outdated = key(latest) > key(used)
        short    = str
    elif track == 'commit':
        latest   = latest_commit(repository)
        outdated = latest != used
        short    = lambda commit: commit[:7]
    else:
        raise ValueError(f'unknown track value {track!r}')
    return {
        'name':     name,
        'used':     short(used),
        'latest':   short(latest),
        'outdated': outdated,
        'compare':  f'{repository}/compare/{used}...{latest}',
    }


def main():
    parser = argparse.ArgumentParser(
        description='Check the libraries in lib/ext against their upstream repositories.')
    parser.add_argument('--json', action='store_true', help='print the result in JSON format')
    parser.add_argument('--versions', type=Path, default=VERSIONS, metavar='FILE',
        help='versions file (default: lib/ext/versions.json)')
    args = parser.parse_args()

    result, failed = [], False
    for name, lib in json.loads(args.versions.read_text()).items():
        try:
            result.append(check(name, lib))
        except (KeyError, ValueError, subprocess.SubprocessError) as error:
            reason = (getattr(error, 'stderr', None) or str(error)).strip()
            print(f'{name}: check failed: {reason}', file=sys.stderr)
            failed = True

    if args.json:
        print(json.dumps(result, indent=2))
    else:
        for lib in result:
            if lib['outdated']:
                print(f"{lib['name']}: {lib['used']} -> {lib['latest']} ({lib['compare']})")
            else:
                print(f"{lib['name']}: {lib['used']} up to date")
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
