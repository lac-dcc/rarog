#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
export ALLOCATION_TYPE="dynamic"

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

mkdir -p $TMP_RESULTS_PATH

# Apply lowering pipeline
/usr/bin/time --format="time elapsed: %e\n" -o "$LOWERING_LOG" $RAROG_OPT_PATH \
    --rarog-lowering-pipeline="$ALLOCATION_HOISTING $DEALLOCATION_HOISTING" \
    $LINALG_MODEL -o $LOWERED_MODEL