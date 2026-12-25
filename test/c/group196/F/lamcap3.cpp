extern "C" int printf(const char *, ...);
namespace n {
  int z(int q) {
    int h(int);
    extern int ex;
    auto b = [] { return h(2) + ex; };
    auto c = [] { return [] { return ex; }(); };
    auto d = [&] { return h(q) + ex + q; };
    auto e = [=] { return h(q) - ex; };
    auto f = [q] { return h(q) * ex; };
    struct L { int g() { return h(3) + ex; } } l;
    return b() + c() + d() + e() + f() + l.g();
  }
  int h(int k) { return k * 2; }
  int ex = 3;
}
struct P { int a, b; } gp = {4, 5};
int ga[3] = {1, 2, 3};
struct C { static int s; int m; int f() {
    int &r = s; int &rb = gp.b; int &r1 = ga[1]; int &rm = m; int (&fr)(int) = n::h;
    auto a = [] { r++; rb += 2; r1 = 9; return r + rb + r1 + fr(4); };
    auto b = [&] { rm = 6; return rm + rb; };
    return a() + b() + m; } };
int C::s = 20;
int main() {
  C c = {1};
  printf("%d %d\n", n::z(5), c.f());
  printf("%d %d %d %d\n", C::s, gp.b, ga[1], c.m);
}
