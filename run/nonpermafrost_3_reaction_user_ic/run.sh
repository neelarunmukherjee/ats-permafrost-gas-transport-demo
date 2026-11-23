#!/bin/bash
# nonpermafrost / 3_reaction_user_ic: 4 yr.  Needs the gas-transport ATS build on PATH.
cd "$(dirname "$0")" && ats --verbosity=low ../../inputs/nonpermafrost_3_reaction_user_ic.xml > out.log 2>&1 && echo DONE > run.done || echo FAILED > run.failed
