struct A2 { int x, y; }; struct B0 { B0(int) {} };
struct A : B0 { int a; int b; A(int x) : b(x), a(x), B0(1) {} int m(int q) { return a; } private: int pv; static int sm; };
int f(int p1) {
  auto l = [&](int lp) { return p1; }; auto l2 = [p1, k = 3]() { return 1; };
  typedef int TT; using UU = int; if (int k = p1) { } while (int m = p1) p1 = m; int z = l2(); auto [q1, q2] = A2{}; return l(1); }
namespace { int anonf() { return 1; } int anonv; }
template <class T> int tf(T a, int unusedp) { T zz = a; int y = 1; return a; }
