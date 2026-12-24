extern "C" int printf(const char *, ...);
extern "C" { int abs(int), labsx(int), lab2(int); int twice(int x) { return x * 2; } int cvar(int, ...); double cb(double x, double (*f)(double)) { return f(x); } }
double abs(double x) { return x < 0 ? -x : x; } struct C { double r, i; }; double abs(const C &c) { return c.r + c.i; }
double twice(double x) { return x * 3; } long twice(long x, int y); extern "C" int labsx(int x) { return x + 100; }
int lab2(int x) { return x + 200; } int lab2_by_symbol(int) asm("lab2"); int cvar(int a, ...) { return a + 1; } namespace n { extern "C" int nc(int x) { return x + 7; } double nc(double x) { return x + 0.5; } double abs(float) { return 99; } }
extern "C" { typedef int I; int late(I); } int late(int x) { return x - 1; } char late(char c) { return c + 1; }
long twice(long x, int y) { return x * y; }
int main() { double (*p)(double) = twice; int (*q)(int) = twice; int (*r)(int) = &abs;
  printf("%g %d %d %g %ld %g %d %d %g\n", ::abs(-2.5), abs(-3), twice(2), twice(2.5), twice(3L, 4), abs(C{ 1, 2 }), p(1.0) == 3.0, q(5), cb(1.5, twice));
  printf("%d %d %d %d %d %g %g %d %c %d\n", lab2(1), lab2_by_symbol(2), labsx(1), cvar(1, 2), n::nc(1), n::nc(1.0), n::abs(1.0f), late(5), late('a'), r(-9)); }
