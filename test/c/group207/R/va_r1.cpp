extern "C" int printf(const char *, ...);
namespace c0 {
struct F { int w; F(...) : w(3) {} F(const F &o) : w(o.w + 10) {} }; int run() { F f(3); printf("%d\n", f.w); return 0; }
}
namespace c1 {
struct F { int w; F(double) : w(1) {} F(...) : w(3) {} }; int run() { F f('c'); F g("x"); return f.w * 10 + g.w; }
}
namespace c2 {
struct F { int w; explicit F(...) : w(3) {} F(const F &o) : w(o.w + 10) {} }; int run() { F f(3); return f.w; }
}
namespace c3 {
struct F { int w; F(int, ...) : w(3) {} F(const F &o) : w(o.w + 10) {} }; int run() { F g(4); F h(2.5); return h.w + g.w; }
}
namespace c4 {
struct F { int w; F(...) : w(3) {} F(F &&o) : w(o.w + 10) {} }; int run() { F f(3); F *p = new F(4); F g = 5; F h{6}; int r = f.w + p->w * 2 + g.w * 4 + h.w; delete p; return r + F(7).w; }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run());
  printf(" = %d\n", c1::run());
  printf(" = %d\n", c2::run());
  printf(" = %d\n", c3::run());
  printf(" = %d\n", c4::run());
}
