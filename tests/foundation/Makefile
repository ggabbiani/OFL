# Makefile for automatic test source generation
#
# This file is part of the 'OpenSCAD Foundation Library' (OFL) project.
#
# Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>
#
# SPDX-License-Identifier: GPL-3.0-or-later

T_LIST			= 2d 2d-ellipse 2d_closest 2d_grid 2d_vmanage 3d 3d_funcs 3d_vmanage algo assertions base_geo \
base_list base_string bend bend2 connect core-comparison core-symbols cutout_manifesto \
dimensions extrusion fillet frame hole inventory label layout limits lists parm polymorphic \
square torus trace traits-engine tube util

# only tests with a .conf have a generated source: hand written ones (ex.
# cutout_manifesto) must survive clean-sources
SOURCES			= $(foreach t,$(T_LIST),$(if $(wildcard $(t)-test.conf),$(t)-test.scad))
RESULTS			= $(foreach t,$(T_LIST),$(t)-test.echo)

# $(info $$RESULTS is [${RESULTS}])

include $(FUNCTIONS) $(DEF_RULES)

.PRECIOUS: $(SOURCES)
.DEFAULT_GOAL := help

sources: $(SOURCES)	## create test sources

runs: $(RESULTS)	## trigger tests

clean-results:		## delete a test run result files
	$(call aggregate-prologue)
	@for f in $(RESULTS) ; do rm -fr $$f ; done
	$(call aggregate-epilogue)

clean-sources:	## delete test sources, sources will be rebuilt at first test run
	printf "$(COLOR_YELLOW)Cleaning tests/foundation sources? (Y/N):$(COLOR_RESET) "
	read -p "" confirm && [[ $$confirm == [yY] ]] || exit 1
	$(call aggregate-prologue)
	@for f in $(SOURCES) ; do rm -f $$f ; done
	$(call aggregate-epilogue)

help: ## Shows this help
	@grep -Eh '^[a-zA-Z0-9_/%. -]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
