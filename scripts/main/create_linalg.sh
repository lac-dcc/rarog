#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"

source ${RAROG_ROOT}/scripts/main/config.sh
source $PYTHON_VENV_PATH

mkdir -p $TMP_RESULTS_PATH

# Convert ONNX model to MLIR (torch dialect)
if ! [ -f $MLIR_MODEL ]; then
    torch-mlir-import-onnx $ONNX_MODEL -o $MLIR_MODEL
fi

# Lower from torch to linalg dialect
if ! [ -f $LINALG_MODEL ]; then
    torch-mlir-opt \
        --torch-onnx-to-torch-backend-pipeline \
        --torch-backend-to-linalg-on-tensors-backend-pipeline \
        $MLIR_MODEL -o $LINALG_MODEL
fi
