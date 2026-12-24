#include <cstdio>
#include <cstdlib>
#include <vector>
#include <string>
#include <vector.pl>
template <class T> T sum(const std::vector<T> &v) { T s{}; for (const T &x : v) s += x; return s; }
template <class T> std::string str(const T &x) { return std::to_string(x) + "."; }
template <class F, class T> auto app(F f, T x) { return f(x); }
int main() { std::vector<int> v{1, 2, 3}; ::vector<int> w = [4, 5]; std::string s = str(25); auto f = [](int x) { return x * 2; };
  printf("%d %s %d %zu %d\n", sum(v), s.c_str(), app(f, 4), len(w), app([&](int k) { return w[k]; }, 1)); return 0; }
