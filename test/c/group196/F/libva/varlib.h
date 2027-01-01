#ifndef VARLIB_H
#define VARLIB_H
#include <stdarg.h>
struct Var {
  static int sum(int n, ...) { va_list a; va_start(a, n); int t = 0; for (int i = 0; i < n; i++) t += va_arg(a, int); va_end(a); return t; }
};
#endif
