int gv = 1;
struct A { int x; static int sx;
  void set(int x) { this->x = x; }
  void loc() { int x = 1; (void)x; }
  void sl() { int sx = 1; (void)sx; }
  int y() { int y = 2; return y; }
  A(int x) : x(x) {}
  A(int x, int) { this->x = x; }
  static void st(int x) { (void)x; } };
int sh(int gv) {
  { int gv = 2; (void)gv; }
  for (int i = 0; i < 2; i++) { { int i = 3; (void)i; } }
  return gv; }
int loc2() { int gv = 3; return gv; }
struct B2 : A { int x; B2(int x) : A(x), x(x) {} int z(int x) { return x; } };
struct B3 : A { B3() : A(1) {} int z() { int x = 2; return x; } int w(int x) { return x; } };
namespace n { int nv; int f() { int nv = 1; return nv; } int g() { int gv = 2; return gv; } }
int en() { enum { gv = 3 }; return gv; }
int st() { static int gv; return gv; }
int ty() { typedef int gv; gv a = 1; return a; }
int lam(int p) { auto l = [](int p) { return p; }; auto m = [p] { int p = 2; return p; }; auto n = [&] { int p = 3; return p; }; auto o = [p](int q) { { int q = p; return q; } }; auto r = [p = p + 1] { return p; }; return l(1) + m() + n() + o(1) + r(); }
int cat() { int e = 0; try { throw 1; } catch (int e) { return e; } return e; }
int bd() { int a = 1; { int arr[2] = {1, 2}; auto [a, b] = arr; return a + b; } return a; }
int cnd(int c) { if (int c = 2) return c; while (int c = 0) { } return c; }
struct F { int m; int h() { auto l = [](int m) { return m; }; auto k = [this] { int m = 1; return m; }; return l(1) + k(); } };
template <class T> T tp(T v) { { T v = 1; (void)v; } return v; }
int utp() { return tp(1); }
struct G { int a; void f() { struct L { int a; int g(int a) { return a; } }; } };
