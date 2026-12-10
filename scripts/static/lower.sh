#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
export ALLOCATION_TYPE="static"

source "${RAROG_ROOT}/scripts/main/config_args.sh" $@
RETURN_CODE=$?
if [[ $RETURN_CODE != 0 ]]
then
    exit $RETURN_CODE
fi

ALLOCATION_HEURISTIC="${ALLOCATION_HEURISTIC:-first-fit}"
ILP_FILE="${ILP_FILE:-ilp_allocation_output/model_1.out}"

if ! [ -f $LINALG_MODEL ] || $FRESH
then
    bash ${RAROG_ROOT}/scripts/main/create_linalg.sh
fi

INSTRUMENTED_OUTPUT=$(echo $MODEL_OUTPUT | sed 's/\/static\//\/instrumented\//')

if ! [ -f $INSTRUMENTED_OUTPUT ] || $FRESH
then
    echo "Instrumentation not found, running instrumentation"
    bash "${RAROG_ROOT}/scripts/instrumented/run.sh" $@
fi

/usr/bin/time --format="time elapsed: %e\n" -o "$LOWERING_LOG" $RAROG_OPT_PATH \
    --rarog-lowering-pipeline="$ALLOCATION_HOISTING $DEALLOCATION_HOISTING" \
    --static-allocation="result-file=${INSTRUMENTED_OUTPUT} allocation-heuristic=${ALLOCATION_HEURISTIC} ilp-file=${ILP_FILE}" \
    $LINALG_MODEL -o $LOWERED_MODEL #> /dev/null
