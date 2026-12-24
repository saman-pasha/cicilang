#include <vector>
#include <cstdio>
#include <initializer_list>
struct A { int v; A(int x) : v(x) { std::printf("+%d ", v); } ~A() { std::printf("-%d ", v); } };
namespace b8 {
struct B { int k; B(int x) : k(x) {} B(const B &o) : k(o.k + 10) { std::printf("c "); } ~B() { std::printf("~%d ", k); } }; struct H { B b[2]; H() : b{1, 2} {} H &self() { std::printf("self "); return *this; } };
int run() { H h; for (B e : h.b) std::printf("%d ", e.k); for (B e : h.self().b) std::printf("%d ", e.k); for (const B &e : h.self().b) std::printf("%d ", e.k); for (auto &e : h.b) e.k++; for (const auto &e : h.b) std::printf("%d ", e.k); std::printf("\n");  return 0; }
}
namespace b9 {
struct T { int v; T(int x) : v(x) {} }; struct U { int v; int w; }; int run() { for (const T &e : {T(1), T(2)}) std::printf("%d ", e.v); for (T e : {T(1), T(2)}) std::printf("%d ", e.v); for (auto &e : {T(3), T(4)}) std::printf("%d ", e.v); for (U u : {U{1, 2}, U{3, 4}}) std::printf("%d ", u.w); for (auto &&e : {T(5)}) std::printf("%d ", e.v); std::printf("\n"); return 0; }
}
namespace b10 {
struct T { int v; T(int x) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } ~T() { std::printf("-%d ", v); } }; T mk(int k) { return T(k); }
int run() { for (const T &e : {T(1), mk(2)}) std::printf("%d ", e.v); T a(7); for (T e : {a, T(8)}) std::printf("%d ", e.v); std::printf("\n"); return 0; }
}
namespace b11 {
struct T { int v; T(int x) : v(x) {} }; struct S { int m; int f() { int s = 0; for (const T &e : {T(m), T(2)}) s += e.v; for (T e : {T(m)}) s += e.v; auto l = [&] { for (const T &e : {T(m), T(s)}) s += e.v; }; l(); return s; } }; template<class X> int g(X x) { int s = 0; for (const T &e : {T(x), T(1)}) { if (e.v == 1) break; s += e.v; } return s; } int run() { S s{5}; std::printf("%d %d\n", s.f(), g(9)); return 0; }
}
int main() { b8::run(); b9::run(); b10::run(); b11::run(); return 0; }
