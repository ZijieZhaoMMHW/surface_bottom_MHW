#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
source sh/config.sh
: "${BASE:?Set BASE to your existing folder on Gadi}"
[[ $BASE =~ ^/[a-zA-Z0-9_./-]+$ ]] || exit 2
dest=$BASE/surface_bottom_MHW_$(date +%Y%m%d_%H%M%S)_$$
ssh "$HOST" "mkdir '$dest'"
scp -r code sh README.md LICENSE.txt NOTICE "$HOST:$dest/"
echo "ssh $HOST"
echo "cd $dest"
