// a va_list handed to a function (1.6.171; AAPCS64 B.4 rule on a composite larger than 16 bytes, System V x86-64 3.5.7): the
// callee walks its own view of the list, so on aarch64 Linux, where a va_list is a struct of 32 bytes passed by a copy, the
// caller's list is where it was after the call, and on x86-64, where it is an array passed by its address, it moved. Each
// case here reads a list once after its va_start, or by va_copy, which every machine prints alike
#include <stdarg.h>
#include <stdio.h>
static int sum(int n, va_list ap) { int s = 0; for (int i = 0; i < n; i++) s += va_arg(ap, int); return s; }
static int vlen(const char *f, va_list ap) { return vsnprintf(0, 0, f, ap); }
static int once(int n, ...) { va_list ap; va_start(ap, n); int a = sum(n, ap); va_end(ap); return a; }
static int twice_copy(int n, ...) { va_list ap, bp; va_start(ap, n); va_copy(bp, ap); int a = sum(n, ap); int b = sum(n, bp); va_end(bp); va_end(ap); return a * 100 + b; }
static int both(char *b, int cap, const char *f, ...) { va_list ap, bp; va_start(ap, f); va_copy(bp, ap); int n = vlen(f, ap); int m = vsnprintf(b, (size_t)cap, f, bp); va_end(bp); va_end(ap); return n * 100 + m; }
static int restart(int n, ...) { va_list ap; va_start(ap, n); int a = sum(n, ap); va_end(ap); va_start(ap, n); int b = sum(n, ap); va_end(ap); return a * 100 + b; }
static int deep2(int n, va_list ap) { return sum(n, ap); }
static int deep1(int n, va_list ap) { va_list bp; va_copy(bp, ap); int a = deep2(n, bp); va_end(bp); return a + deep2(n, ap); }
static int outer(int n, ...) { va_list ap; va_start(ap, n); int r = deep1(n, ap); va_end(ap); return r; }
static double mixed(int n, ...) { va_list ap; va_start(ap, n); double d = 0; for (int i = 0; i < n; i++) { d += va_arg(ap, int); d += va_arg(ap, double); } va_end(ap); return d; }
static int ptr_walk(int n, va_list *ap) { int s = 0; for (int i = 0; i < n; i++) s += va_arg(*ap, int); return s; }
static int by_ptr(int n, ...) { va_list ap; va_start(ap, n); int a = ptr_walk(1, &ap); int b = ptr_walk(n - 1, &ap); va_end(ap); return a * 100 + b; }
int main(void) {
  char b[32];
  printf("%d %d %d %s %d\n", once(3, 1, 2, 3), twice_copy(2, 3, 4), both(b, 32, "%d-%d", 7, 8), b, restart(2, 5, 6));
  printf("%d %.1f %d\n", outer(2, 5, 6), mixed(2, 1, 0.5, 2, 0.25), by_ptr(3, 7, 8, 9));
  return 0;
}
