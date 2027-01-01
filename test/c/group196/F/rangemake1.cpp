#include <string>
#include <vector>
#include <cstdio>
#include <initializer_list>
struct A { int v; A(int x) : v(x) { std::printf("+%d ", v); } ~A() { std::printf("-%d ", v); } };
namespace b1 {
int run() { int a[2] = {1, 2}; for (const A &e : a) std::printf("%d ", e.v); std::printf("\n");  return 0; }
}
namespace b2 {
int run() { std::vector<int> a = {1, 2}; for (const A &e : a) std::printf("%d ", e.v); std::printf("\n");  return 0; }
}
namespace b3 {
int run() { for (const A &e : {1, 2}) std::printf("%d ", e.v); std::printf("\n");  return 0; }
}
namespace b4 {
int run() { int a[2] = {1, 2}; for (A &&e : a) std::printf("%d ", e.v); for (A e : a) std::printf("%d ", e.v); std::printf("\n");  return 0; }
}
namespace b5 {
int run() { std::vector<int> a = {1, 2}; for (A e : a) { if (e.v == 2) break; std::printf("%d ", e.v); } std::printf("\n");  return 0; }
}
namespace b6 {
int run() { for (A e : {1, 2}) std::printf("%d ", e.v); std::printf("\n");  return 0; }
}
namespace b7 {
int run() { std::string a[2] = {"a long string that is allocated by itself", "b"}; for (std::string s : a) { s += "x"; std::printf("%s ", s.c_str()); } for (auto s : a) { s += "y"; if (s[0] == 'b') continue; std::printf("%s ", s.c_str()); } std::printf("%s\n", a[0].c_str());  return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b5::run(); b6::run(); b7::run(); return 0; }
