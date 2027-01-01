int f3(...) { __builtin_va_list ap; __builtin_va_start(ap, 0); __builtin_va_end(ap); return 0; }
#include <stdarg.h>
int f4(int n, ...) { va_list ap; va_start(ap); va_end(ap); return 0; }
