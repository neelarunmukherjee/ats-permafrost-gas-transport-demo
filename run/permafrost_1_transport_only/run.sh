#!/bin/bash
# permafrost / 1_transport_only: 1 yr.  Needs the gas-transport ATS build on PATH.
cd "$(dirname "$0")" && ats --verbosity=low ../../inputs/permafrost_1_transport_only.xml > out.log 2>&1 && echo DONE > run.done || echo FAILED > run.failed
