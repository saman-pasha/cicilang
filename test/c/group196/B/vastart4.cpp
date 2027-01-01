#include <cstdarg>
#include <cstdio>
struct W { int f(int n, ...); static int g(const char *f, ...); W(int n, ...); };
int W::f(int n, ...) { va_list ap; va_start(ap, n); int r = va_arg(ap, int); va_end(ap); return r; }
int W::g(const char *f, ...) { va_list ap; va_start(ap, f); int r = vprintf(f, ap); va_end(ap); return r; }
W::W(int n, ...) { va_list ap; va_start(ap, n); std::printf("%d\n", va_arg(ap, int)); va_end(ap); }
template <class T> T sum(T a, int n, ...) { va_list ap; va_start(ap, n); T r = a; while (n--) r += va_arg(ap, T); va_end(ap); return r; }
namespace N { int h(int a, int b, ...) { va_list ap; va_start(ap, b); int r = va_arg(ap, int); va_end(ap); return r; } }
int main() { W w(1, 5); std::printf("%d %d %d %d\n", w.f(1, 7), W::g("%d;", 3), sum(1, 2, 3, 4), N::h(1, 2, 9)); auto l = [](int n, ...) { va_list ap; va_start(ap, n); int r = va_arg(ap, int); va_end(ap); return r; }; std::printf("%d\n", l(1, 8)); return 0; }
