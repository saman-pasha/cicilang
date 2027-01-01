#include <cstdio>
int over(int (*f)(int, int)) { return f(1, 2); }
int over(int (*f)(int)) { return f(1); }
int apply(int (*f)(int), int x) { return f(x); }
int apply(int (*f)(int, int), double x) { return f(1, 2); }
int many(int (*f)(int, int, int)) { return f(1, 2, 3); }
struct S { int v; int call(int (*f)(int)) { return f(v); } S(int (*f)(int)) : v(f(4)) {} };
int main() {
  std::printf("%d %d\n", over([](auto v) { return v * 3; }), over([](auto a, auto b) { return a * 7 + b; }));
  std::printf("%d\n", apply([](auto v) { return v * 3; }, 5));
  std::printf("%d %d\n", many([](auto... v) { return (0 + ... + v); }), many([](auto a, auto... v) { return ((a * 9) + ... + v); }));
  S s([](auto v) { return v + 1; });
  std::printf("%d\n", s.call([](auto v) { return v * 2; }));
}
