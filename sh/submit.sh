#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source sh/config.sh
mode=${1:-}
dry=${2:-}
[[ $# -le 2 && ( -z $dry || $dry == --dry-run ) ]] || exit 2
: "${PROJECT:?Set PROJECT to the charging project}"
if [[ -z "$dry" ]]; then
    command -v qsub >/dev/null
    mkdir -p "$OUT/logs"
fi

submit() {
    export TASK=$1 CODE=${2:-0}
    name=mhw_${2:-$TASK}
    args=(-P "$PROJECT" -q "$QUEUE" -N "$name" -l "ncpus=1,mem=$MEM,walltime=$WALLTIME")
    if [[ -n "$STORAGE" ]]; then args+=(-l "storage=$STORAGE"); fi
    args+=(-v TASK,CODE,DATA,BATHY,MEOW,GLODAP,OUT,LICENCE_MODULE,MATLAB_MODULE -o "$OUT/logs/")
    if [[ "$dry" == --dry-run ]]; then
        echo "TASK=$TASK CODE=$CODE qsub ${args[*]} sh/run.sh"
    else
        qsub "${args[@]}" sh/run.sh
    fi
}

case "$mode" in
    prepare|combine|glodap|maps) submit "$mode" ;;
    all|[0-9]*)
        list="$OUT/regions.txt"
        [[ -s $list && -r "$OUT/domain.mat" ]] || { echo "Run prepare first" >&2; exit 1; }
        if [[ $mode == all ]]; then
            while read -r code; do
                [[ $code =~ ^[0-9]+$ ]] || exit 2
                submit region "$code"
            done < "$list"
        else
            grep -Fxq "$mode" "$list" || exit 2
            submit region "$mode"
        fi ;;
    *) echo "Usage: bash sh/submit.sh prepare|all|CODE|combine|glodap|maps [--dry-run]"; exit 2 ;;
esac
