#include <stdio.h>
#include <stdarg.h>
void logv(const char *f, va_list ap) { vprintf(f, ap); vfprintf(stdout, "x", f); }
void lg(const char *f, ...) { va_list ap; va_start(ap, f); logv(f, 3); logv(f, f); vprintf(f, 1); va_end(ap); unsigned long *q = 3; logv(f, ap); q = f; }
int s2(const char *f, va_list ap) { int k = va_arg(f, int); k += va_arg(ap, int); return k; }
