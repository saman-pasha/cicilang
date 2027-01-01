#include <cstdio>
#include <functional>
#include <vector>
#include <map>
#include <string>
#include <string_view>
namespace n1 {
struct Add { int k; int operator()(int x) const { return x + k; } };
int go() { std::function<int(int)> t; { Add a{ 3 }; t = a; } std::function<int(int)> u = Add{ 4 }; return t(5) + u(1); }
}
namespace n2 {
int go() { std::vector<std::function<int(int)>> t(3); int k = 7; t[0] = std::bind(std::minus<int>{}, std::placeholders::_1, std::ref(k)); t[1] = [&k](int x) { return x + k; }; t[2] = [](int x) { return x * 2; }; return t[0](5) + t[1](1) + t[2](4); }
}
namespace n3 {
int go() { std::map<std::string, std::function<int(int)>> t; int k = 7; { int z = 3; t["a"] = [z](int x) { return x + z; }; } t["b"] = std::bind(std::plus<int>{}, 2, std::placeholders::_1); t["c"] = [&](int x) { return x * k; }; return t["a"](5) + t["b"](1) + t["c"](4); }
}
namespace n4 {
int go() { int z = 1, k = 2; std::vector<std::reference_wrapper<int>> r; r.push_back(z); { r.push_back(std::ref(k)); int &j = k; r.push_back(j); auto w = std::ref(k); r.push_back(w); } r[1].get() += 3; return r[0] + k + r[2] + r[3]; }
}
namespace n5 {
int ap(std::function<int(int)> f, int k) { return f(k); } int add(int &n, int k) { n += k; return n; }
int go() { int n = 1; int r = ap(std::bind(add, std::ref(n), std::placeholders::_1), 4); { int m = 2; r += ap(std::bind(add, std::ref(m), std::placeholders::_1), 4); auto g = std::bind(add, std::ref(m), 3); r += g(); } return r * 10 + n; }
}
namespace n6 {
int go() { std::vector<std::function<int(int)>> t(1); t[0] = std::bind(std::minus<int>{}, std::placeholders::_1, 7); return t[0](5) + 10; }
}
namespace n7 {
int go() { std::vector<std::function<int(int)>> t(1); t[0] = [](int x) { return x + 1; }; return t[0](5) + 10; }
}
namespace n8 {
int go() { std::function<int(int)> t; t = std::bind(std::minus<int>{}, std::placeholders::_1, 7); return t(5) + 10; }
}
namespace n9 {
int go() { std::vector<std::string_view> m(2); std::string b = "b"; m[0] = b; m[1] = "x"; m[0] = m[1]; return m[0].size(); }
}
namespace n10 {
int go() { std::map<int, std::vector<int *>> m; std::vector<int *> w; int y = 7; w.push_back(&y); m[1] = w; m[2] = m[1]; m[1].clear(); return *m[2][0]; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
}
