// a va_list handed twice to a function that walks it, and to vsnprintf (1.6.171): what the second walk reads is the machine's
// -- on aarch64 Linux a va_list is a struct that AAPCS64 passes by a copy, so the caller's list is where it was and the second
// walk reads the first arguments again; on x86-64 it is an array passed by its address, and the second walk goes on. The
// cross gate builds this file for aarch64 and holds its line to gcc's and clang's build's
#include <stdarg.h>
#include <stdio.h>
static int sum(int n, va_list ap) { int s = 0; for (int i = 0; i < n; i++) s += va_arg(ap, int); return s; }
static int twice(int n, ...) { va_list ap; va_start(ap, n); int a = sum(n, ap); int b = sum(n, ap); va_end(ap); return a * 100 + b; }
static int vlen(const char *f, va_list ap) { return vsnprintf(0, 0, f, ap); }
static int both(char *b, int cap, const char *f, ...) { va_list ap; va_start(ap, f); int n = vlen(f, ap); int m = vsnprintf(b, (size_t)cap, f, ap); va_end(ap); return n * 100 + m; }
static int pass2(int n, va_list ap) { return sum(n, ap) + sum(n, ap); }
static int outer(int n, ...) { va_list ap; va_start(ap, n); int r = pass2(n, ap); va_end(ap); return r; }
struct holder { int k; va_list ap; };
static int held(struct holder *h, int n) { return sum(n, h->ap) * 100 + sum(n, h->ap); }
static int in_struct(int n, ...) { struct holder h; h.k = n; va_start(h.ap, n); int r = held(&h, n); va_end(h.ap); return r; }
int main(void) { char b[32]; printf("%d %d %s %d %d\n", twice(2, 3, 4, 5, 6), both(b, 32, "%d-%d", 7, 8), b, outer(2, 5, 6, 7, 8), in_struct(2, 1, 2, 3, 4)); return 0; }
