#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
export ALLOCATION_TYPE="instrumented"
ADD_MAIN=${ADD_MAIN:-true}
RUN_BUFFERIZATION=${RUN_BUFFERIZATION:-true}

source "${RAROG_ROOT}/scripts/main/config_args.sh" $@
RETURN_CODE=$?
if [[ $RETURN_CODE != 0 ]]
then
    exit $RETURN_CODE
fi

if ! [ -f $LINALG_MODEL ] || $FRESH
then
    bash ${RAROG_ROOT}/scripts/main/create_linalg.sh
fi

$RAROG_OPT_PATH \
    --rarog-lowering-pipeline="$ALLOCATION_HOISTING $DEALLOCATION_HOISTING add-main-function=$ADD_MAIN run-mlir-bufferization=$RUN_BUFFERIZATION" \
    --instrument-malloc \
    $LINALG_MODEL -o $LOWERED_MODEL