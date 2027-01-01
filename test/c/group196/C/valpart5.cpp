// 1.6.214: ... over the library's containers too
#include <vector>
#include <map>
#include <tuple>
#include <memory>
extern "C" int printf(const char *, ...); struct P { int v; int a[2]; }; struct R { int &r; int *p; P in; }; struct W { P p; P &get() { return p; } P val() { return p; } P *ptr() { return &p; } P &operator*() { return p; } P *operator->() { return &p; } P &operator[](int) { return p; } }; int g = 1; P gp; R mk() { return R{g, &g, {1, {2, 3}}}; } P &rp() { return gp; } P &&xp() { return static_cast<P &&>(gp); }
int main() { mk().r = 5; *mk().p += 2; mk().p[0]++; W w{{1, {2, 3}}}; w.get().v = 4; w.ptr()->v++; (*w).v++; w->v++; w[0].v++; rp().v = 3; w.get().a[1] = 9; std::vector<P> v(2); v[0].v = 6; v.back().v = 7; v.begin()->v++; v.at(0).v++; std::map<int, P> m; m[3].v = 8; std::tuple<P, int> t; std::get<0>(t).v = 9; auto u = std::make_unique<P>(); u->v = 10; (*u).v++; P arr[2]; for (auto &x : arr) x.v = 2; auto l = [&]() -> P & { return w.p; }; l().v += 100;
  printf("%d %d %d %d %d %d %d %d %d\n", g, w.p.v, gp.v, w.p.a[1], v[0].v, v[1].v, m[3].v, std::get<0>(t).v, u->v + arr[1].v); }
