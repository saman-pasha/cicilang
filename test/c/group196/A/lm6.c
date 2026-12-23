/* A guarded library header gives its macros once, a name that the file undefines before it stays undefined (1.6.196,
   pp_table_void/4), and one that the file defines yields to a header's own #define after it */
#include <stdio.h>
#include <l1.h>
#include <l2.h>
#include <l1.h>
#include <inttypes.h>
#undef INT8_MAX
#include <stdint.h>
#ifdef INT8_MAX
#error INT8_MAX is defined again
#endif
#define VAL 7
#include <l2.h>
#define L3 VAL
#undef offsetof
#include <stddef.h>
#ifdef offsetof
int off = 1;
#else
int off;
#endif
int main(void) { printf("%d %d\n", VAL, L3); return 0; }
