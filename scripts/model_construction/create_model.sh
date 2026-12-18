#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"

AUX=${TMP_RESULTS_PATH:-$RAROG_ROOT/tmp}
export TMP_RESULTS_PATH=${AUX}/dynamic/$MODEL_NAME

source "${RAROG_ROOT}/scripts/main/config_args.sh" $@
source $PYTHON_VENV_PATH

mkdir -p "${TMP_RESULTS_PATH}"

python3 "${RAROG_ROOT}/scripts/model_construction/buffer2mlir.py" \
    "${MODEL_PATH}/${MODEL_NAME}.csv" \
    -o $LINALG_MODEL --func-name csv2mlir

mkdir -p ${AUX}/instrumented/$MODEL_NAME
cp $LINALG_MODEL ${AUX}/instrumented/$MODEL_NAME/.

for HEURISTIC in $ALLOCATION_HEURISTICS
do
    mkdir -p ${AUX}/static-${HEURISTIC}/$MODEL_NAME
    cp $LINALG_MODEL ${AUX}/static-${HEURISTIC}/$MODEL_NAME/.
done
