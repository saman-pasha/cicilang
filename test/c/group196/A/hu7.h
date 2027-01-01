#include <stdlib.h>
static void unw(void) { __builtin_unwind_init(); }
static void *frob(void *p) { return __builtin_frob_return_addr(p); }
static int off(void) { return __builtin_eh_return_data_regno(0); }
static int sc(int *p) { return __scoped_atomic_load_n(p, 5, 0); }
