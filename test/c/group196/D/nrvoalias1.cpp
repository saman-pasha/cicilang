#include <cstdio>
#include <vector>
#include <queue>
#include <utility>
#include <functional>
struct Tk { int v; Tk(int x) : v(x) {} Tk(const Tk &o) : v(o.v) { printf("copy "); } Tk(Tk &&o) : v(o.v) { printf("move "); } ~Tk() {} };
std::vector<double> f(int s) { std::vector<double> d; using P = std::pair<double, int>; std::priority_queue<P, std::vector<P>, std::greater<P>> q; q.push({0, s}); q.push({-1, 7}); while (!q.empty()) { auto [c, u] = q.top(); q.pop(); d.push_back(c + u); } return d; }
std::vector<std::pair<double, int>> g(int s) { using P = std::pair<double, int>; std::vector<P> v; v.push_back({s, 1}); v.emplace_back(2.5, 3); return v; }
Tk h(int k) { using T = Tk; T t(k); t.v++; return t; }
int main() { for (double x : f(3)) printf("%g ", x); auto v = g(4); printf("%g %d %zu\n", v[0].first, v[1].second, v.size()); Tk t = h(5); printf("%d\n", t.v); }
