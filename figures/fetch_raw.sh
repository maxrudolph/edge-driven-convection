#!/bin/bash
# Copy the snapshots that the figures need from hive (and one from shasta):
#     ./fetch_raw.sh RAWDIR        then: python3 prepare_data.py RAWDIR
# Run it again when the unfinished revision runs have completed. Read-only on
# both machines. Override the login with HIVE=user@host or SHASTA=user@host.
set -eu
RAW=${1:?usage: fetch_raw.sh RAWDIR}
HIVE=${HIVE:-rudolph@hive.hpc.ucdavis.edu}
SHASTA=${SHASTA:-shasta.eps.ucdavis.edu}
mkdir -p "$RAW/20km_1530_fissure"

ssh -x "$HIVE" 'bash -s' <<'REMOTE' | tar xf - -C "$RAW"
P=/quobyte/rudolphgrp/pzeh; Q=/quobyte/rudolphgrp/max; T=$(mktemp -d); cd $T
add(){ # name dir pvtu
 mkdir -p $1; cp $2/$3 $1/; for v in $(grep -oE 'Source="[^"]*"' $2/$3 | cut -d'"' -f2); do cp $2/$(dirname $3)/$v $1/; done; }
last(){ grep DataSet $1/solution.pvd | tail -1 | grep -oE 'file="[^"]*"' | cut -d'"' -f2; }
for c in 10km_1330 10km_1430 10km_1530 20km_1330 20km_1430 30km_1330 30km_1430 30km_1530 40km_1330 40km_1430 40km_1530; do d=$(ls -d $P/$c/output-*-final); add ${c}_fissure $d $(last $d); done
for m in 13 14 15; do d=$Q/enceladus-5km/output-5km-${m}30-final; add 5km_${m}30_fissure $d $(last $d); cp $d/statistics 5km_${m}30_fissure/; cp $d/heat_flux_map/$(ls $d/heat_flux_map | grep '^heat_flux_top' | sort -t. -k2,2n | tail -1) 5km_${m}30_fissure/heat_flux_top.txt; done
for h in 5 10 20 30 40; do d=$Q/enceladus-nofissure/output-${h}km-1430-nofiss; add ${h}km_1430_nofissure $d $(last $d); done
for h in 5 10 20; do d=$Q/enceladus-2fissures/output-${h}km-1430-2fissures; add ${h}km_1430_twofissures $d $(last $d); cp $d/heat_flux_map/$(ls $d/heat_flux_map | grep '^heat_flux_top' | sort -t. -k2,2n | tail -1) ${h}km_1430_twofissures/heat_flux_top.txt; done
d=$P/20km_1430/output-20km-1430-final; for n in 00000 00006 00026 00096 00296 00996; do add time_$n $d solution/solution-$n.pvtu; done
tar cf - . ; rm -rf $T
REMOTE

# The 20 km, 1e15 Pa s output folder on hive no longer has its snapshots.
ssh -x "$SHASTA" 'cd /work/max/edge-driven-convection/pooneh_models/output-20km-1530-final &&
  tar cf - solution/solution-04274.*' | tar xf - -C "$RAW/20km_1530_fissure" --strip-components 1
