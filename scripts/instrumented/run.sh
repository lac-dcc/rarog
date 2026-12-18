#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
export ALLOCATION_TYPE="instrumented"

source "${RAROG_ROOT}/scripts/main/config_args.sh" $@
RETURN_CODE=$?
if [[ $RETURN_CODE != 0 ]]
then
    exit $RETURN_CODE
fi

if ! [ -f $LOWERED_MODEL ] || $FRESH
then
    bash "${RAROG_ROOT}/scripts/instrumented/lower.sh" $@
fi

$MLIR_RUNNER $LOWERED_MODEL \
    --entry-point-result=void \
    --shared-libs=$SINK \
    --shared-libs=$INSTRUMENTED_MALLOC \
    --shared-libs=$MLIR_UTILS \
    --shared-libs=$MLIR_C_UTILS > /dev/null 2> $MODEL_OUTPUT