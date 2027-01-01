#include <stdio.h>
struct A { int a; constexpr A(int a) : a(a) {} virtual int f() const { return a; } virtual int g() { return 1; } }; struct B { int b = 9; virtual int h() const { return b; } };
struct C : A, B { constexpr C() : A(4) {} int f() const override { return a * 10; } int h() const override { return b + a; } }; struct V { int v = 3; virtual int k() { return v; } }; struct W : virtual V { int w = 8; int k() override { return v + w; } };
A ga(1); constexpr A ca(2); C gc; const C cc; B gb; W gw; A arr[2] = {5, A(6)}; static B sb; struct H { A a{7}; C c; } gh; H hs[2]; constinit A ci(11);
template <class T> int call(const T &t) { return t.f(); } int hh(const B &b) { return b.h(); }
int main() { printf("%d %d %d %d\n", call<A>(ga), call<A>(ca), call<A>(gc), call<A>(cc)); printf("%d %d %d %d\n", hh(gc), hh(cc), hh(gb), hh(sb)); V &v = gw; printf("%d %d %d\n", v.k(), call<A>(arr[1]), call<A>(gh.a) + call<A>(gh.c)); printf("%d %d %d\n", hh(hs[1].c), call<A>(hs[1].a), call<A>(ci)); static const C sc; static A sa(12); printf("%d %d\n", hh(sc), call<A>(sa)); ga = A(3); printf("%d %d\n", call<A>(ga), ga.g()); }
