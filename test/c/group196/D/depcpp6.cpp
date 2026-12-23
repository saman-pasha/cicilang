// overloads of which one is deprecated, a local and a parameter that hide a name, a deprecated function's own uses, an extern "C" block's, a later declaration's
[[deprecated("a")]] int f(int);
int f(double);
[[deprecated]] int g(int); [[deprecated]] int g(double);
typedef int old_t [[deprecated("old")]];
extern "C" { __attribute__((deprecated("c"))) int cf(int); int cg(int); }
enum E { e0, e1 [[deprecated("e")]], e2 = e1 };
int g(int x) { old_t y = x; return y + e1; }
[[deprecated]] static int h() { old_t z = e1; return z + cf(1); }
struct A { int e1; int m [[deprecated]] = 0; int old() const { return e1 + m; } };
int k(int e1, A a, A *p) { int old_t = 1; return e1 + old_t + a.e1 + p->m + p->old(); }
template <class T> struct W { T t; [[deprecated("wt")]] int n; int q() { return n; } };
int main() {
  int r = f(2.0) + g(1) + g(2.0) + cf(2) + cg(3);
  auto l = [](old_t v) -> old_t { return v; };
  { using old_t = long; old_t w = 2; r += w; }
  return r + l(1) + (int)sizeof(old_t[2]) + static_cast<old_t>(1.5);
}
