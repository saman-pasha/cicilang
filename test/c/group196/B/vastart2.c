#include <stdarg.h>
enum { E }; int f3(int n, ...) { va_list ap; va_start(ap, E); va_end(ap); return 0; }
int f4(int n, ...) { va_list ap; va_start(ap, 0); va_end(ap); return 0; }
int f5(int n, ...) { va_list ap; va_start(ap, 1); va_end(ap); return 0; }
int f6(int n, ...) { va_list ap; va_start(ap, n + 1); va_end(ap); return 0; }
int f7(int m, int n, ...) { va_list ap; va_start(ap, m); va_end(ap); return 0; }
int f8(int m, int n, ...) { va_list ap; int k; va_start(ap, k); va_end(ap); return 0; }
