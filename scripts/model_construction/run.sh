#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
export MODEL_NAME="prog"

source "${RAROG_ROOT}/scripts/config_args.sh" $@
source $PYTHON_VENV_PATH

mkdir -p "${RAROG_ROOT}/tmp"

python3 "${RAROG_ROOT}/scripts/model_construction/buffer2mlir.py" \
    "${RAROG_ROOT}/idealloc/benchmarks/minimalloc/A.1048576.csv" \
    -o $LINALG_MODEL --func-name tf2onnx

if ! [ -f $INSTRUMENTED_MODEL ] || $FRESH
then
    bash "${RAROG_ROOT}/scripts/lower_instrumented.sh" $@
fi

$MLIR_RUNNER $INSTRUMENTED_MODEL \
    --entry-point-result=void \
    --shared-libs=$INSTRUMENTED_MALLOC \
    --shared-libs=$SINK \
    --shared-libs=$MLIR_UTILS \
    --shared-libs=$MLIR_C_UTILS > /dev/null 2> $INSTRUMENTED_OUTPUT


mkdir -p "${RAROG_ROOT}/ilp_allocation_input"

OUTPUT_FILE="${RAROG_ROOT}/ilp_allocation_input/${MODEL_NAME}.in"

$RAROG_OPT_PATH \
    --rarog-lowering-pipeline="$ALLOCATION_HOISTING $DEALLOCATION_HOISTING" \
    --memory-allocation-instantiation="result-file=${INSTRUMENTED_OUTPUT}" \
    $LINALG_MODEL -o /dev/null > $OUTPUT_FILE

python3 "${RAROG_ROOT}/ilp/gurobi.py" $OUTPUT_FILE

# export ALLOCATION_HEURISTIC=ilp

# if ! [ -f $STATIC_MODEL ] || $FRESH
# then
#     bash "${RAROG_ROOT}/scripts/lower_static_allocation.sh" $@
# fi