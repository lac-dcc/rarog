#include <stdint.h>

/* Opaque sink for memref<?xi8> (lowered to the expanded descriptor:
   allocated ptr, aligned ptr, offset, size, stride). Keep this in a
   separate translation unit so nothing can inline it away. */
void sink(void *allocated, void *aligned, int64_t offset,
          int64_t size, int64_t stride) {
  (void)allocated; (void)aligned; (void)offset; (void)size; (void)stride;
}
