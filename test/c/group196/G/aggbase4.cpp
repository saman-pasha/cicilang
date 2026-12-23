// ... in the library's initializer lists and a call of a member function (1.6.196)
#include <cstdio>
#include <vector>
#include <optional>
#include <memory>
#include <map>
struct S { int a, b; }; struct P { S s; int k; }; struct E { }; struct V : E { int x, y; }; struct C { int a; int g() const { return a; } };
int main() { std::vector<S> v = { { 1, 2 }, { 3, 4 } }; v.push_back({ 5, 6 }); v.push_back(S{ 7 }); std::vector<P> p{ { { 1, 2 }, 3 } }; p.push_back({ { 4, 5 }, 6 }); std::optional<S> o = S{ 1, 9 }; std::optional<P> q{ { { 1, 2 }, 8 } }; std::map<int, P> m; m[3] = { { 7, 8 }, 9 }; m.insert({ 4, { { 1, 1 }, 2 } });
  std::vector<V> w = { { {}, 1, 2 }, V{ {}, 3, 4 } }; w.push_back({ {}, 5, 6 }); auto u = std::make_unique<C>(C{ 5 }); std::vector<C> c = { { 1 }, { 2 } }; C arr[] = { { 3 }, { 4 } };
  std::printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", v[1].b, v[2].b, v[3].a, p[1].s.b, p[1].k, o->b, q->k, m[3].k, m[4].s.a, w[1].y, w[2].x, u->g(), c[1].g(), arr[1].g()); }
