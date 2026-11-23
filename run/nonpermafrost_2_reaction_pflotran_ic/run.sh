#!/bin/bash
# nonpermafrost / 2_reaction_pflotran_ic: 4 yr.  Needs the gas-transport ATS build on PATH.
cd "$(dirname "$0")" && ats --verbosity=low ../../inputs/nonpermafrost_2_reaction_pflotran_ic.xml > out.log 2>&1 && echo DONE > run.done || echo FAILED > run.failed
