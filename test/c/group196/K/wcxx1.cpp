#include <cstdio>
struct A { int a; int b; A(int x) : b(x), a(x) {} int m(int q) { int loc = 3; return a; } int n(int) { return b; } ~A() {} };
struct P { int x; }; struct D { ~D(); }; D::~D() {}
static int unusedf(int a) { return a; }
static int usedf(int a, unsigned b) { return a < b; }
namespace { int anonf() { return 1; } int anonv; }
template <class T> int tf(T a, int unusedp) { T zz = a; int y = 1; return a; }
template <class T> struct TC { int k(int up) { int uv; return 1; } };
int f(int p1, int p2, const char *) {
  int u1; int u2 = p1; int u3; u3 = 5; P pp; P pq = {1}; A aa(1); D dd; const int c = 4; int &r = u2; auto z = 3.5; int arr[3];
  for (int i = 0; i < 3; i++) {}
  for (int v : arr) {}
  if (int k = p1) { }
  auto l = [&](int lp) { return p1; }; auto l2 = [p1, c]() { return 1; };
  unsigned n = 3; for (int i = 0; i < n; i++) std::printf("%d", i);
  try { throw 1; } catch (int e) { }
  static int s1; enum { X1, X2 }; typedef int TT; using UU = int; struct L { int q; };
  return usedf(1, 2) + tf(1, 2) + TC<int>{}.k(1); }
int main() { return f(1, 2, "a"); }
