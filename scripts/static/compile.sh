#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
export ALLOCATION_TYPE="static"

source "${RAROG_ROOT}/scripts/main/config_args.sh" $@
RETURN_CODE=$?
if [[ $RETURN_CODE != 0 ]]
then
    exit $RETURN_CODE
fi

if ! [ -f $LOWERED_MODEL ] || $FRESH
then
    bash "${RAROG_ROOT}/scripts/static/lower.sh" $@
fi

if ! [ -f $MODEL_LL_FILE ] || $FRESH
then
    /usr/bin/time --format="time elapsed: %e\nmax memory used: %M\n" -o "$TRANSLATION_LOG" \
        $MLIR_TRANSLATE --mlir-to-llvmir $LOWERED_MODEL -o $MODEL_LL_FILE
fi

if ! [ -f $MODEL_BINARY ] || $FRESH
then
    /usr/bin/time --format="time elapsed: %e\nmax memory used: %M\n" -o "$COMPILATION_LOG" \
        $CLANG -fuse-ld=lld \
        -Wno-override-module \
        -Wl,-rpath,$MLIR_LIBS \
        -Wl,-rpath,$RAROG_LIBS \
        -L $MLIR_LIBS \
        -L $RAROG_LIBS \
        -l mlir_runner_utils \
        -l mlir_c_runner_utils \
        -l instrumented_malloc \
        -l static_malloc \
        -l sink \
        -lm -o2 \
        $MODEL_LL_FILE -o $MODEL_BINARY
fi
