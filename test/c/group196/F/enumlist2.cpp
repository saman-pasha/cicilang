#include <cstdio>
#include <cstddef>
enum class C { x, y }; enum D { d0, d1 }; enum E : unsigned char { e0, e1 }; enum class F : long long { f };
struct S { enum K : short { k1 = 3, k2 }; C c{1}; E e{7}; K k = k2; K k3{k1}; C c4 = C::y; C c5 = {C::y}; C c6{}; C c7 = {}; S() : k3{9} {} int g() { K l = {k1}; K m{4}; return l + m; } };
struct A { C c; int n; E e; }; C r1() { return {C::y}; } E r2() { return {e1}; } D r3() { return {}; } D r4() { return {d1}; } int r5() { return {5}; }
void p(C c) { std::printf("%d ", (int)c); } void p2(const C &c) { std::printf("%d ", (int)c); } int o(C) { return 1; } int o(int) { return 2; }
C ga{5}; E gb{255}; F gc{1LL << 40}; C gd = {C::y}; C ge[2] = {C::y, {C::y}}; std::byte by{0x0F}; const C gf{7}; static C gh{8};
template <class T> T tt(int i) { T t{i}; return t; }
int main() { S s; A a = {C::y, 2, e1}; A a2{{C::y}, 3, {e1}}; C c; c = {5}; c = {C::y}; c = {}; E e; e = {e1}; e = {200}; int i; i = {3}; C c2 = C{6}; C c3(C{7}); C *q = new C{9}; const int n = 8; E e3{n}; short sh = 5; F f{sh}; bool b = {true}; double d = {1}; auto l = [](C x) { return (int)x; }; D dd = {d1}; dd = {d0}; C arr[2]{}; 
  p({C::y}); p2({C::y}); p(C{4}); int o5 = o({5}), ox = o({C::x}); std::printf("%d %d\n", o5, ox); std::printf("%d %d %d %d %d %d %d %d %d\n", (int)s.c, s.e, s.k, s.k3, (int)s.c4, (int)s.c5, (int)s.c6, (int)s.c7, s.g());
  std::printf("%d %d %d %d %d %d %lld %d %d %d %d\n", (int)a.c, (int)a2.e, (int)r1(), r2(), r3() + r4() + r5(), (int)ga, (long long)gc, (int)ge[1], (int)by, (int)gf, (int)gh); std::printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", (int)c, e, i, (int)c2, (int)c3, (int)*q, e3, (int)f, b, (int)d, l(C::y), dd, (int)tt<C>(3)); delete q; return gb == 255 && (int)gd == 1 && (int)arr[1] == 0 ? 0 : 1; }
