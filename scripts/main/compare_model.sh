#!/bin/bash

RAROG_ROOT="$(cd "$(dirname ${BASH_SOURCE[0]})/../.." && pwd)"
STATIC_ALLOCATIONS="first-fit idealloc"

AUX=${TMP_RESULTS_PATH:-$RAROG_ROOT/tmp}

# source "${RAROG_ROOT}/scripts/main/config_args.sh" $@
# RETURN_CODE=$?
# if [[ $RETURN_CODE != 0 ]]
# then
#     exit $RETURN_CODE
# fi

# Run dynamic allocation

echo -e "Processing dynamic allocation"

export TMP_RESULTS_PATH=${AUX}/dynamic/$MODEL_NAME

echo "Compiling dynamic binary"
bash "${RAROG_ROOT}/scripts/dynamic/compile.sh" $@
echo "Compilation finished"

source "${RAROG_ROOT}/scripts/main/config.sh"

DYNAMIC_OUTPUT_TAILED="${MODEL_OUTPUT}.tailed"

# Running dynamic model
echo "Running dynamic model"
/usr/bin/time --format="time elapsed: %e\nmax memory used: %M\n" \
    -o "$EXECUTION_LOG" $MODEL_BINARY > $MODEL_OUTPUT 2> $BINARY_LOG

tail -n1 $MODEL_OUTPUT > $DYNAMIC_OUTPUT_TAILED

rm $MODEL_OUTPUT
rm $MODEL_BINARY
rm $MODEL_LL_FILE
rm $LOWERED_MODEL

echo -e "Finished processing dynamic allocation\e[0m\n\n"



# # Pre-process ILP file

echo -e "Processing ILP model"


# # Run static allocations


for STATIC_ALLOCATION in $STATIC_ALLOCATIONS
do
    echo -e "Processing ${STATIC_ALLOCATION} static allocation"

    export TMP_RESULTS_PATH=${AUX}/static-${STATIC_ALLOCATION}/$MODEL_NAME
    export ALLOCATION_HEURISTIC=$STATIC_ALLOCATION

    echo "Compiling static binary"
    bash "${RAROG_ROOT}/scripts/static/compile.sh" $@
    echo "Compilation finished"

    source "${RAROG_ROOT}/scripts/main/config.sh"

    STATIC_OUTPUT_TAILED="${MODEL_OUTPUT}.tailed"

    # Running dynamic model
    echo "Running dynamic model"
    /usr/bin/time --format="time elapsed: %e\nmax memory used: %M\n" \
        -o "$EXECUTION_LOG" $MODEL_BINARY > $MODEL_OUTPUT 2> $BINARY_LOG

    tail -n1 $MODEL_OUTPUT > $STATIC_OUTPUT_TAILED

    diff $DYNAMIC_OUTPUT_TAILED $STATIC_OUTPUT_TAILED
    if [[ $? != 0 ]]
    then
        echo -e "\e[0;31mERROR:\e[0m $STATIC_ALLOCATION output differs from dynamic output"
        exit 1
    fi

    rm $MODEL_OUTPUT
    rm $STATIC_OUTPUT_TAILED
    rm $MODEL_BINARY
    rm $MODEL_LL_FILE
    rm $LOWERED_MODEL

    echo -e "Finished processing ${STATIC_ALLOCATION} static allocation\e[0m\n\n"
done

# if ! [ -f $STATIC_BINARY ]
# then
#     echo "Compiling static binary"
#     bash "${RAROG_ROOT}/scripts/compile_static_allocation.sh" $@
#     echo "Compilation finished"
# fi

# STATIC_OUTPUT_TAILED="${STATIC_OUTPUT}.tailed"

# # Running static model
# echo "Running dynamic model"
# /usr/bin/time --format="time elapsed: %e\nmax memory used: %M\n" \
#     -o "$STATIC_EXECUTION_LOG" $STATIC_BINARY > $STATIC_OUTPUT 2> $STATIC_LOG

# tail -n1 $STATIC_OUTPUT > $STATIC_OUTPUT_TAILED

# echo -e "Finished processing dynamic allocation\e[0m\n"

# # Comparing outputs
# diff $DYNAMIC_OUTPUT_TAILED $STATIC_OUTPUT_TAILED
# if [[ $? = 0 ]]
# then
#     rm $DYNAMIC_OUTPUT
#     rm $DYNAMIC_OUTPUT_TAILED
#     rm $DYNAMIC_BINARY
#     rm $DYNAMIC_LL_FILE
#     rm $DYNAMIC_MODEL
#     rm $STATIC_OUTPUT
#     rm $STATIC_OUTPUT_TAILED
#     rm $STATIC_BINARY
#     rm $STATIC_LL_FILE
#     rm $STATIC_MODEL
#     rm $INSTRUMENTED_MODEL
#     rm $LINALG_MODEL
# else
#     echo -e "\e[0;31mERROR:\e[0m Static output differs from dynamic output"
#     exit 1
# fi
