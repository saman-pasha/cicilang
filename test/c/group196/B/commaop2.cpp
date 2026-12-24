// a class's value on either side of the built-in comma and of the program's operator (1.6.196)
#include <cstdio>
struct A { int v; ~A() { std::printf("~A%d\n", v); } }; struct B { int w; };
int operator,(const A &a, const B &b) { std::printf("op %d %d\n", a.v, b.w); return a.v * 10 + b.w; }
int cnt; int nx() { std::printf("nx\n"); return ++cnt; }
A mk(int v) { std::printf("mk%d\n", v); return A{v}; }
int main() {
  A a{1}; B b{2};
  int r = (nx(), a, b); std::printf("%d\n", r);
  r = (nx(), nx(), mk(3), b); std::printf("%d\n", r);
  mk(4), nx(); std::printf("--\n");
  r = (mk(5), nx(), a, b); std::printf("%d\n", r);
  mk(6), mk(7), nx(), mk(8), b; std::printf("%d\n", cnt);
  for (int i = 0; i < 2; mk(9), i++) std::printf("i%d\n", i);
  return 0;
}
