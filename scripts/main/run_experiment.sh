#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
RAROG_OPT_PATH="${RAROG_ROOT}/build/bin/rarog-opt"

CREATE_MODEL_SCRIPT="${RAROG_ROOT}/scripts/model_construction/create_model.sh"
COMPARE_MODEL_SCRIPT="${RAROG_ROOT}/scripts/main/compare_model.sh"
GET_STATISTICS_SCRIPT="${RAROG_ROOT}/scripts/main/get_statistics.py"
GEN_CSV_SCRIPT="${RAROG_ROOT}/scripts/main/gen_csv.py"
export JSON_RESULTS_PATH="${RAROG_ROOT}/Results/Malloc/json/"
export CSV_RESULT_PATH="${RAROG_ROOT}/Results/Malloc/csv/"

mkdir -p $JSON_RESULTS_PATH $CSV_RESULT_PATH

TEST_SET="${TEST_SET:-small}"

if [[ $TEST_SET = "full" ]]
then
    # BENNU_MODELS="alexnet googlenet inception_v3 mnasnet1_0 mobilenet_v2 resnet101 resnet152 resnet18 resnet34 resnet50 shufflenet squeezenet"
    IOPDDL_MODELS="G_1 S_1"
    # LINUX_MODELS="lldb0"
    MINIMALLOC_MODELS="A.1048576 B.1048576 C.1048576 D.1048576 E.1048576 F.1048576 G.1048576 H.1048576 I.1048576 J.1048576 K.1048576"
    SOMAS_TENSORS_MODELS="pangu_2.6B resnet50"
elif [[ $TEST_SET = "small" ]]
then
    # BENNU_MODELS="shufflenet squeezenet"
    IOPDDL_MODELS="G_1"
    # LINUX_MODELS="lldb0"
    MINIMALLOC_MODELS="A.1048576"
    SOMAS_TENSORS_MODELS="resnet50"
else
    echo "Unknown test set"
    exit 1
fi

export ALLOCATION_HEURISTICS="first-fit ilp idealloc"

for i in $BENNU_MODELS
do
    export MODEL_PATH="${MODEL_PATH:-$RAROG_ROOT/bennu_models}"
    export MODEL_NAME=$i
    export TMP_RESULTS_PATH=${RAROG_ROOT}/tmp/bennu
    export ADD_MAIN=true
    export RUN_BUFFERIZATION=true
    
    echo "Processing model ${i}"

    bash $COMPARE_MODEL_SCRIPT -ad
done

for i in $IOPDDL_MODELS
do
    export MODEL_PATH="${RAROG_ROOT}/idealloc/benchmarks/iopddl"
    export MODEL_NAME=$i
    export TMP_RESULTS_PATH=${RAROG_ROOT}/tmp/iopddl
    export ADD_MAIN=false
    export RUN_BUFFERIZATION=false

    echo "Processing model ${i}"
    bash $CREATE_MODEL_SCRIPT

    bash $COMPARE_MODEL_SCRIPT -ad
done

for i in $LINUX_MODELS
do
    export MODEL_PATH="${RAROG_ROOT}/idealloc/benchmarks/linux"
    export MODEL_NAME=$i
    export TMP_RESULTS_PATH=${RAROG_ROOT}/tmp/linux
    export ADD_MAIN=false
    export RUN_BUFFERIZATION=false

    echo "Processing model ${i}"
    bash $CREATE_MODEL_SCRIPT

    bash $COMPARE_MODEL_SCRIPT -ad
done

for i in $MINIMALLOC_MODELS
do
    export MODEL_PATH="${RAROG_ROOT}/idealloc/benchmarks/minimalloc"
    export MODEL_NAME=$i
    export TMP_RESULTS_PATH=${RAROG_ROOT}/tmp/minimalloc
    export ADD_MAIN=false
    export RUN_BUFFERIZATION=false

    echo "Processing model ${i}"
    bash $CREATE_MODEL_SCRIPT

    bash $COMPARE_MODEL_SCRIPT -ad
done

for i in $SOMAS_TENSORS_MODELS
do
    export MODEL_PATH="${RAROG_ROOT}/idealloc/benchmarks/somas_tensors"
    export MODEL_NAME=$i
    export TMP_RESULTS_PATH=${RAROG_ROOT}/tmp/somas_tensors
    export ADD_MAIN=false
    export RUN_BUFFERIZATION=false

    echo "Processing model ${i}"
    bash $CREATE_MODEL_SCRIPT

    bash $COMPARE_MODEL_SCRIPT -ad
done

# python3 $GEN_CSV_SCRIPT