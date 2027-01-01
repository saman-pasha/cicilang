// an auto reference over the array member of a const object, and over a captured array, is a reference to const (1.6.215)
#include <cstdio>
struct A { int m[2][3]; int n[2]; int f() const { int s = 0; for (auto &q : m) for (int x : q) s += x; for (auto &k : n) s += k; return s; } };
template <class T> int g(const T &t) { int s = 0; for (auto &q : t.m) for (auto &x : q) s += x; for (auto &&q : t.m) s += q[0]; return s; }
int main() { A a{{{1, 2, 3}, {4, 5, 6}}, {7, 8}}; int z[2][2] = {{1, 2}, {3, 4}}; auto l = [=] { int s = 0; for (auto &r : z) for (int x : r) s += x; return s; };
  for (auto &r : a.m) for (auto &x : r) x++; std::printf("%d %d %d\n", a.f(), g(a), l()); return 0; }
