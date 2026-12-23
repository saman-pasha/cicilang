// hidden friends beside C functions of their names, in a class, a namespace's class and a template's instance, and overloads
// with an ellipsis by their symbols (1.6.196)
#include <unistd.h>
#include <string.h>
#include <stdlib.h>
extern "C" int printf(const char *, ...);
struct Conn { int fd; friend int read(Conn &c, int n) { return c.fd + n; } friend int write(const Conn &c) { return c.fd * 2; }
    friend int close(Conn &c); friend bool operator==(const Conn &a, const Conn &b) { return a.fd == b.fd; } };
int close(Conn &c) { c.fd = -1; return 5; }
namespace net { struct Sock { int n; friend int abs(const Sock &s) { return s.n < 0 ? -s.n : s.n; } friend int strcmp(const Sock &a, const Sock &b) { return a.n - b.n; } }; }
template <class T> struct W { T v; friend int access(const W &w, int k) { return (int)w.v + k; } };
int logf(int lv, const char *f, ...);
int logf(const char *f, ...) { __builtin_va_list ap; __builtin_va_start(ap, f); int r = __builtin_va_arg(ap, int); __builtin_va_end(ap); return r; }
int logf(int lv, const char *f, ...) { __builtin_va_list ap; __builtin_va_start(ap, f); int r = __builtin_va_arg(ap, int); __builtin_va_end(ap); return lv * r; }
int logp(const char *f, ...) asm("_Z4logfPKcz");
int main() {
    Conn c{7}; const net::Sock s{-4}, t{3}; W<double> w{2.5};
    printf("%d %d %d\n", read(c, 1), (int)read(-1, 0, 0), write(c));
    printf("%d %d %d %d\n", abs(s), abs(-9), strcmp(s, t), strcmp("a", "a"));
    printf("%d %d\n", access(w, 3), access("/", F_OK));
    printf("%d %d %d\n", logf("%d", 8), logf(3, "%d", 8), logp("%d", 9));
    printf("%d %d %d\n", close(c), c.fd, close(-1));
}
