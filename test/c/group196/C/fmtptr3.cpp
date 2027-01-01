#include <stdarg.h>
#include <stdio.h>
void (*log1)(const char *, ...) __attribute__((format(printf, 1, 2))), (*lg2)(int, const char *, ...) __attribute__((format(scanf, 2, 3)));
struct ops { int (*err)(void *, const char *, ...) __attribute__((format(printf, 2, 3))); void (*v)(const char *, va_list) __attribute__((format(printf, 1, 0))); int (*plain)(const char *, ...); };
static int real(void *c, const char *f, ...) { va_list a; va_start(a, f); int r = vprintf(f, a); va_end(a); return r; }
static struct ops o = { real, nullptr, nullptr };
int main(void) {
  struct ops *p = &o; int n = 3; const char *s = "x"; size_t z = 4;
  p->err(p, "%d %s\n", n, s);
  p->err(p, "%s\n", n);
  o.err(&o, "%zu %d\n", z);
  o.err(&o, "%d\n", n, s);
  if (log1) { log1("%d", s); lg2(1, "%d", n); log1(s); }
  if (p->plain) p->plain("%d", s);
  if (n > 5) p->err(p, "%f", n), o.err(&o, "%d", 1.5);
  return 0;
}
