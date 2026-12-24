#include <cstdio>
#include <cstdlib>
#include <vector>
#include <string>
#include <map>
#include <functional>
#include <optional>
#include <sstream>
#include <iostream>
#include <vector.pl>
template <class T> T sum(const std::vector<T> &v) { T s{}; for (const T &x : v) s += x; return s; }
template <class T> std::string str(const T &x) { std::ostringstream o; o << x; return o.str(); }
template <class F, class T> auto app(F f, T x) { return f(x); }
int main() { std::vector<int> v{1, 2, 3}; std::map<std::string, int> m{{"a", 1}}; ::vector<int> w = [4, 5]; std::optional<int> o = 3; std::function<int(int)> f = [](int x) { return x * 2; };
  std::cout << sum(v) << ' ' << str(2.5) << ' ' << app(f, 4) << ' ' << m["a"] << ' ' << *o << ' ' << len(w) << ' ' << app([&](int k) { return w[k]; }, 1) << '\n'; return 0; }
