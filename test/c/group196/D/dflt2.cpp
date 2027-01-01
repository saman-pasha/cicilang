// the names of a default argument and of a default member initializer are the declaration's, whatever local the caller or the constructor has of the name (1.6.196)
#include <cstdio>
#include <vector>
int x = 5; const int cx = 4; constexpr int kx = 3; typedef int I; namespace n { const int nc = 31; inline int nf() { return 32; } enum { NE = 33 }; }
struct B { int v; B(int a = x) : v(a) { } }; struct D : B { int w; D(int x) : B(), w(x) { } D(char) : B(7), w(0) { } }; struct D2 : B { D2(int x) { v += x; } };
template <class T> struct Q { static T s; T m(T a = s, T b = T(x)) { return a * 100 + b; } T d = s; T e = T(x); Q() { } Q(T s, int x) { d += s + x; } }; template <class T> T Q<T>::s = 6;
template <class T, int N = 2> T tf(T a, T b = N, int c = cx) { return a * 100 + b * 10 + c; }
int ff(int a = cx, int b = kx, int c = n::nc, int d = n::nf(), int e = n::NE, int f = sizeof(x)) { return a + b * 10 + c + d + e + f; }
struct R { int a = 1; int f() { return a + 1; } int b = f(); int c = this->a; int d = a > 0 ? x : 0; R(int a, int f) { c += a + f; } };
struct T2 { R r = R(1, 2); std::vector<int> v = std::vector<int>(x, 9); int n = v.size(); };
int main() {
  int x = 1, cx = 0, kx = 0, nc = 0, nf = 0, NE = 0, s = 0, N = 0, a = 0, b = 0, v = 0, r = 0; D d(2), dc('a'); D2 d2(10); std::printf("%d %d %d %d\n", d.v, d.w, dc.v, d2.v);
  Q<int> q, q2(1, 2); std::printf("%d %d %d %d %d\n", q.m(), q.m(1), q.d, q.e, q2.d); std::printf("%d %d\n", tf(1), ff()); R rr(4, 5); std::printf("%d %d %d %d\n", rr.a, rr.b, rr.c, rr.d); T2 t; T2 t3{}; std::printf("%d %d %d\n", (int)t.v.size(), t.n, t3.n);
  auto l = [&](int q) { return ff(q) + d.v; }; std::printf("%d\n", l(1)); int (*p)(int, int) = nullptr; (void)p; return x + cx + kx + nc + nf + NE + s + N + a + b + v + r - 1;
}
