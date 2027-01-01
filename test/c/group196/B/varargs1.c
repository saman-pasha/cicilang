#include <stdarg.h>
int v1(va_list ap) { return va_arg(ap, char); }
int v2(char c, ...) { va_list ap; va_start(ap, c); va_end(ap); return 0; }
int v3(int n, ...) { va_list ap; int k = 1; va_start(ap, k); va_end(ap); return n; }
int v4(int n, ...) { va_list ap; va_start(ap, n); short s = va_arg(ap, short); _Bool b = va_arg(ap, _Bool); float f = va_arg(ap, float); va_end(ap); return s + b + f; }
int main(void) { return 0; }
