# OpenSCAD Foundation Library

[![Tests](https://github.com/ggabbiani/OFL/actions/workflows/tests.yml/badge.svg)](https://github.com/ggabbiani/OFL/actions/workflows/tests.yml)
[![Publish Documentation](https://github.com/ggabbiani/OFL/actions/workflows/docs.yml/badge.svg)](https://github.com/ggabbiani/OFL/actions/workflows/docs.yml)

![Cover](800x600/cover.png)

**O**penSCAD **F**oundation **L**ibrary (OFL) is a foundation library for OpenSCAD integrating concepts not included natively in the OpenSCAD language and providing an extendible standardized API base.

## Install

1. download and expand the library
2. modify the OPENSCADPATH Environment Variable to point the __lib/__ directory of this repo as described in [OpenSCAD Library Folder](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Libraries#Library_Locations)
3. from the root directory of the library run `make lib`: for copyright reasons the STL files of the spiral knurl nuts are not distributed with OFL, this command downloads them from the manufacturer's site
4. include the needed library file(s) in your OpenSCAD code like in the following example:

    ```openscad
    include <OFL/foundation/core.scad>
    ```

## Documentation

OFL comes with three major components:

* [foundation](foundation/README.md) - the core part re-implementing some of the OpenSCAD native 2d/3d modules while adding new ones;
* [vitamins](vitamins/README.md) - client vitamin modules leveraging the foundation.
* [artifacts](artifacts/README.md) - printable artifacts built on top of [foundation components](foundation/README.md) and [vitamins parts](vitamins/README.md);

Projects based on OFL 3.x can be updated following
[Migrating from OFL 3.x to 4.0](migration-4.0.md).

OFL developers can find how to extend the test suite in
[How to create a new test](writing-tests.md).

## Architecture

Every library component is accessed through a set of verb-based APIs (Common API Template), even third part libraries eventually used internally.

![OFL architecture](architecture.png)

## Disclaimer

The following libraries, used and distributed internally this project, are not
part of OFL:

* [NopSCADlib Release v21.48.0](https://github.com/nophead/NopSCADlib/releases/tag/v21.48.0)
* [Round-Anything v1.0.4](https://github.com/Irev-Dev/Round-Anything/releases/tag/1.0.4)
* [scad-utils commit 26f8c2c](https://github.com/openscad/scad-utils/tree/26f8c2cf8124cdafe2fc21f9f9bbf2514e404834)

Each of them can be found in the __lib/__ project directory together with the
release and LICENSE notes provided originally. The versions in use are listed in
__lib/ext/versions.json__: `bin/check-ext.py` compares them with the upstream
ones, and a weekly workflow opens an issue when a new version is available.
