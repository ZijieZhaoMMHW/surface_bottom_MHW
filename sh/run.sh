#!/bin/bash
#PBS -l jobfs=1GB
#PBS -j oe
set -eo pipefail
cd "${PBS_O_WORKDIR:-$(dirname "$0")/..}"
source sh/config.sh
if [[ -n ${PBS_JOBFS:-} ]]; then
    export MATLAB_PREFDIR="$PBS_JOBFS/prefs"
    mkdir -p "$MATLAB_PREFDIR"
    if [[ -n "$LICENCE_MODULE" ]]; then module load "$LICENCE_MODULE"; fi
    module load "$MATLAB_MODULE"
fi
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
case "${1:-${TASK:-test}}" in
    test) expr="example_used" ;;
    prepare) expr="prepare_domain(getenv('MEOW'),bathy,out)" ;;
    region) export CODE=${2:-${CODE:?Specify an ecoregion}}
        expr="run_region(str2double(getenv('CODE')),root,bathy,out)" ;;
    combine) expr="combine_regions(out);check_paper(out)" ;;
    glodap) expr="prepare_glodap(getenv('GLODAP'),bathy,out);match_glodap(root,out)" ;;
    maps) expr="prepare_maps(out,bathy)" ;;
    plot) expr="draw_figures(out)" ;;
    *) echo "Unknown task" >&2; exit 2 ;;
esac
matlab -nodisplay -singleCompThread -batch "addpath('code','-begin');root=getenv('DATA');bathy=getenv('BATHY');out=getenv('OUT');$expr"
