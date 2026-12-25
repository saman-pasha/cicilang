#include <stdarg.h>
int f1(int n, ...) { va_list ap; va_start(ap, x); int r = va_arg(ap, char); va_end(ap); return r; }
int f2(int n, ...) { va_list ap; va_start(ap, n); va_end(ap); return y; }
enum { E }; int f3(int n, ...) { va_list ap; va_start(ap, E); va_end(ap); return 0; }
