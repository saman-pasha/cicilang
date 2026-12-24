#include <cstdio>
#include <utility>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } T(T &&o) : v(o.v) { o.v = -1; std::printf("m%d ", v); } T &operator=(const T &o) { v = o.v; std::printf("=%d ", v); return *this; } T &operator=(T &&o) { v = o.v; o.v = -2; std::printf("M%d ", v); return *this; } ~T() { std::printf("-%d ", v); } };
namespace b1 {
T h(T &&t) { return std::forward<T>(t); } template<class X> X g(X &&x) { return std::forward<X>(x); } int run() { T a(1); T b = h(std::move(a)); T c = g(T(4)); std::printf("|\n"); return 0; }
}
namespace b2 {
int run() { T a(1); T b = (T &&)a; T c = static_cast<T &&>(b); T d(std::forward<T>(c)); T e{(T &&)d}; a = (T &&)e; b = static_cast<T &&>(a); std::printf("|\n"); return 0; }
}
namespace b3 {
struct S { T m; T take() && { return std::move(m); } T tk() { return static_cast<S &&>(*this).m; } T cp() const { return m; } }; int run() { S s{4}; T a = std::move(s).take(); T b = s.tk(); T c = s.cp(); T d = std::move(s).m; std::printf("|\n"); return 0; }
}
namespace b4 {
struct A { T t; A(T &&x) : t(std::move(x)) {} A(T &x, int) : t((T &&)x) {} }; int run() { T q(5); A a(T(3)); A b(q, 1); std::printf("| %d %d\n", a.t.v, b.t.v); return 0; }
}
namespace b6 {
int run() { T a(1), b(2); a = true ? (T &&)b : (T &&)a; T c = a.v ? std::move(a) : T(4); a = 5; a = {6}; a = {}; std::printf("|\n"); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b6::run(); return 0; }
