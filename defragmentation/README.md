The defragmentator will be a system that will work in the following way:

`do`
1. run the allocation system
2. check if the local max load + local makespan exceeds the global max load
3. if it doesn't happen, break
4. define defragmentation points where it happens (i.e. where are "holes" in memory)
5. decide which buffers live at defragmentation points must be moved (i.e. split)
`while (true)`
6. it adds `memcpy` instructions to move the buffers, following the mapping created at step 5


As a **restriction**, the defragmentation must fit within a fragmentation limit, measured in percentage.

As the **objective function**, the defragmentation must minimize the amount of memory moved during program execution (see hypothesis 1)

**Hypothesis 1**: a smaller memory movement, even moving a higher number of buffers (e.g. 5 buffers of size 10MB instead of a buffer of size 100MB) generates a smaller overhead than a larger memory movement.
- How to test: create simple programs that use memcpy and measure time. Try to take into account the cache size, as this can be a corner case for this hypothesis.