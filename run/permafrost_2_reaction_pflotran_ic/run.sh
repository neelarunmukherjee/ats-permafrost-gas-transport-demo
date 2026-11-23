#!/bin/bash
# permafrost / 2_reaction_pflotran_ic: 1 yr.  Needs the gas-transport ATS build on PATH.
cd "$(dirname "$0")" && ats --verbosity=low ../../inputs/permafrost_2_reaction_pflotran_ic.xml > out.log 2>&1 && echo DONE > run.done || echo FAILED > run.failed
