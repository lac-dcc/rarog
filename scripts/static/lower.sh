#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
ALLOCATION_HEURISTIC="${ALLOCATION_HEURISTIC:-first-fit}"
export ALLOCATION_TYPE="static-${ALLOCATION_HEURISTIC}"
ADD_MAIN=${ADD_MAIN:-true}
RUN_BUFFERIZATION=${RUN_BUFFERIZATION:-true}

source "${RAROG_ROOT}/scripts/main/config_args.sh" $@
RETURN_CODE=$?
if [[ $RETURN_CODE != 0 ]]
then
    exit $RETURN_CODE
fi

ILP_FILE="${ILP_FILE:-ilp_allocation_output/model_1.out}"

if ! [ -f $LINALG_MODEL ] || $FRESH
then
    bash ${RAROG_ROOT}/scripts/main/create_linalg.sh
fi

INSTRUMENTED_OUTPUT=$(echo $MODEL_OUTPUT | sed 's/\/static[^/]*\//\/instrumented\//')

if ! [ -f $INSTRUMENTED_OUTPUT ] || $FRESH
then
    AUX=$TMP_RESULTS_PATH
    export TMP_RESULTS_PATH=$(echo $AUX | sed 's/\/static[^/]*\//\/instrumented\//')
    echo "Instrumentation not found, running instrumentation"
    bash "${RAROG_ROOT}/scripts/instrumented/run.sh" $@
    TMP_RESULTS_PATH=$AUX
fi

/usr/bin/time --format="time elapsed: %e\n" -o "$LOWERING_LOG" $RAROG_OPT_PATH \
    --rarog-lowering-pipeline="$ALLOCATION_HOISTING $DEALLOCATION_HOISTING add-main-function=$ADD_MAIN run-mlir-bufferization=$RUN_BUFFERIZATION" \
    --static-allocation="result-file=${INSTRUMENTED_OUTPUT} allocation-heuristic=${ALLOCATION_HEURISTIC} ilp-file=${ILP_FILE}" \
    $LINALG_MODEL -o $LOWERED_MODEL #> /dev/null
