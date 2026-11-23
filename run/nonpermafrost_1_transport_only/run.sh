#!/bin/bash
# nonpermafrost / 1_transport_only: 10 yr.  Needs the gas-transport ATS build on PATH.
cd "$(dirname "$0")" && ats --verbosity=low ../../inputs/nonpermafrost_1_transport_only.xml > out.log 2>&1 && echo DONE > run.done || echo FAILED > run.failed
