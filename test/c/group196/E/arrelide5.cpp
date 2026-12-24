#include <cstdio>
#include <array>
#include <vector>
#include <string>
struct Q { int id; ~Q() { std::printf("~%d ", id); } }; struct W { Q q; int z; }; struct K { Q q[2] = {1, 2}; int n = 3; }; struct C { Q q[2]; W w[2]; C() : q{5, 6}, w{1, 2, 3, 4} {} };
struct S { Q q[2]; int n; }; int sum(S s) { return s.q[0].id + s.q[1].id + s.n; } S mk() { return {7, 8, 9}; } struct P { std::string s; int n; };
struct Outer { Q g[2][2]; W w; }; Q G[2][2] = {1, 2, 3, 4}; static W GW[] = {1, 2, 3, 4};
template <class T, int N> int tot(const T (&a)[N]) { int r = 0; for (auto &x : a) r += x.z; return r; }
int main() {
  K k; std::printf("%d %d\n", k.q[1].id, k.n); C c; std::printf("%d %d %d\n", c.q[1].id, c.w[1].q.id, c.w[1].z);
  std::printf("%d\n", sum(S{1, 2, 3})); std::printf("%d\n", sum({4, 5, 6})); S s = mk(); std::printf("%d %d\n", s.q[1].id, s.n);
  std::array<Q, 2> a = {1, 2}; std::array<W, 2> b{{{1, 2}, {3, 4}}}; std::array<W, 2> d = {1, 2, 3, 4}; std::printf("%d %d %d\n", a[1].id, b[1].z, d[1].z);
  std::vector<W> v{{1, 2}, {3, 4}}; std::printf("%d\n", v[1].z); P p[2] = {"ab", 1, std::string("cd"), 2}; std::printf("%s %d\n", p[1].s.c_str(), p[1].n); P r[] = {"x", 3, "y"}; std::printf("%d %s\n", (int)(sizeof r / sizeof *r), r[1].s.c_str());
  Outer o{1, 2, 3, 4, 5, 6}; std::printf("%d %d %d\n", o.g[1][1].id, o.w.q.id, o.w.z); std::printf("%d %d %d\n", G[1][0].id, (int)(sizeof GW / sizeof *GW), GW[1].z); W t[2] = {1, 2, 3, 4}; std::printf("%d\n", tot(t));
  auto l = [k, c] { return k.q[1].id + c.w[1].z; }; std::printf("%d\n", l()); S *n = new S{1, 2, 3}; std::printf("%d\n", n->n); delete n; S arr[2] = {1, 2, 3, 4, 5, 6}; std::printf("%d %d\n", arr[1].q[0].id, arr[1].n); S e{{1}, 2}; S f{Q{1}, Q{2}, 3}; std::printf("%d %d %d\n", e.q[1].id, e.n, f.n);
}
