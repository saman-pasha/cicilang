// [[deprecated]] on C++'s functions, members, constructors, operators, templates and objects (1.6.196)
#include <cstdio>
[[deprecated("why")]] int f(int);
int f(int x) { return x; }
int f(double x) { return (int)x; }
struct S {
  [[deprecated]] int m() const { return 2; }
  [[deprecated("d")]] int d = 1;
  int e = 2;
  [[deprecated]] static int s() { return 1; }
  [[deprecated("c")]] S(int);
  S() : d(4) {}
  int u() { return m() + d; }
  [[deprecated]] int w() { return m() + d; }
  [[deprecated]] virtual int v() { return 3; }
  [[deprecated]] S operator+(int) const { return *this; }
  [[deprecated]] operator bool() const { return true; }
};
S::S(int k) : d(k) {}
struct [[deprecated]] C { int m() { return f(1); } int k = f(2); };
namespace n { [[deprecated]] int g() { return 1; } template <class T> [[deprecated]] T h(T t, int = 0) { return t; } }
template <class T, class U> [[deprecated]] T t(U x) { return (T)x; }
template <class T> struct Q { [[deprecated]] T q() { return T(); } };
struct P { [[deprecated]] int a; int b; };
[[deprecated]] int gv = 3;
int k1 = f(3);
int main() {
  S s, s2(3);
  S s3 = 4;
  int r = f(1) + f(2.5) +
    f(4);
  r += s.m() + s.d + S::s() + s.v() + s.e;
  S *p = &s;
  r += p->v() + p->d + p->u();
  s + 1;
  if (s) r++;
  r += n::g() + n::h(3) + n::h<long>(3);
  r += t<int>(2.5) + gv;
  Q<int> q; r += q.q();
  P a; a.b = 2; r += a.a + a.b;
  int (*fp)(int) = f;
  int (S::*mp)() const = &S::m;
  auto l = [&] { return f(5) + s.m(); };
  r += l() + fp(1) + (s.*mp)();
  s2.w(); s3.e = 1;
  return r;
}
