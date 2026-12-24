/* cicilang 1.6.214: the errors of va_arg, va_start and va_end */
#include <stdarg.h>
int k; struct S { int a; } s;
int f1(int n, ...) { va_list ap; va_start(ap, n); int r = va_arg(k, int); va_end(ap); return r; }
int f2(int n) { va_list ap; __builtin_va_start(ap, n); return 0; }
int f3(int n, ...) { va_start(k, n); va_end(s); return 0; }

struct F;
int f6(va_list ap) { return va_arg(ap, int); } int f7(va_list *ap) { return va_arg(*ap, int) + va_arg(ap, int); }
int f4(int n, ...) { va_list ap, aq; va_start(ap, n); va_copy(aq, k); char c = va_arg(ap, char); va_end(ap); return c; }
int f9(int n, ...) { va_list ap; __builtin_va_start(ap, n); __builtin_va_arg(ap, int[3]); __builtin_va_arg(ap, struct F); __builtin_va_end(ap); return 0; }
