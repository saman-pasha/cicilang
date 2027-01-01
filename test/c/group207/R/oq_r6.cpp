#include <utility>
extern "C" int printf(const char *, ...);
struct A1 { int operator()() { return 1; } int operator()() const { return 2; } }; struct B1 { int operator()() & { return 1; } int operator()() const & { return 2; } int operator()() && { return 3; } int operator()() const && { return 4; } }; struct D1 : B1 { }; struct V1 { virtual int operator()(int) { return 5; } }; struct W1 : V1 { int operator()(int) override { return 6; } };
int f1(int) { return 9; } struct P1 { int (*p1)(int); };
int go1() { A1 a1; const A1 ca1; B1 b1; const B1 cb1; D1 d1; W1 w1; V1 &v1 = w1; printf("%d %d %d ", static_cast<const A1 &>(a1)(), static_cast<A1 &>(a1)(), const_cast<A1 &>(ca1)()); printf("%d %d %d %d ", static_cast<B1 &&>(b1)(), static_cast<const B1 &>(b1)(), static_cast<const B1 &&>(b1)(), ((B1 &)b1)()); printf("%d %d %d ", std::move(b1)(), std::move(cb1)(), std::forward<B1 &>(b1)()); printf("%d %d ", static_cast<D1 &&>(d1)(), static_cast<B1 &>(d1)()); printf("%d %d ", static_cast<V1 &>(w1)(1), static_cast<V1 &&>(v1)(1)); auto l1 = [](int i1) { return i1; }; printf("%d %d %d ", static_cast<decltype(l1) &>(l1)(7), static_cast<decltype(l1) &&>(l1)(8), std::move(l1)(9)); auto g1 = [n1 = 0](int i1) mutable { return n1 += i1; }; static_cast<decltype(g1) &>(g1)(2); printf("%d ", g1(3)); int (*fp1)(int) = f1; printf("%d %d %d\n", static_cast<int (&)(int)>(f1)(1), static_cast<int (*&)(int)>(fp1)(1), static_cast<int (*)(int)>(f1)(1)); return 0; }
struct A2 { int operator()(short &&) & { return 7; } int operator()(int) const & { return 8; } }; struct B2 : A2 { };
template <class U2, class W2> int goo2(U2 &&u2, W2 &&w2) { return static_cast<U2 &&>(u2)(static_cast<W2 &&>(w2)); }
int go2() { return goo2(B2{}, 1) - 8; }
struct A3 { int operator()(short &&) & { return 7; } int operator()(int) const & { return 8; } }; struct B3 : A3 { };
template <class U3, class W3> int goo3(U3 &&u3, W3 &&w3) { if constexpr (requires { static_cast<U3 &&>(u3)(static_cast<W3 &&>(w3)); }) return 8; else return -1; }
int go3() { return goo3(B3{}, 1) - 8; }
struct A4 { int operator()(int) const & { return 8; } }; struct B4 : A4 { };
template <class U4, class W4> int goo4(U4 &&u4, W4 &&w4) { if constexpr (requires { static_cast<U4 &&>(u4)(static_cast<W4 &&>(w4)); }) return 8; else return -1; }
int go4() { return goo4(B4{}, 1) - 8; }
struct A5 { int operator()(short &&) & { return 7; } int operator()(int) const & { return 8; } }; struct B5 : A5 { };
int go5() { int w5 = 1; B5 b5; return static_cast<B5 &&>(b5)(static_cast<int &&>(w5)) - 8; }
struct P6 { int a6 = 1; P6() { } P6(const P6 &p6) : a6(p6.a6 + 10) { } P6(P6 &&p6) : a6(p6.a6 + 100) { } P6 &operator=(const P6 &) = default; ~P6() { } virtual int v6() const { return 1; } }; struct D6 : P6 { int b6 = 2; int v6() const override { return 2; } }; struct R6 { D6 d6; operator D6() const { return D6(); } }; struct L6 { D6 d6; operator D6 &() { return d6; } }; struct X6 { D6 d6; operator const D6 &() const { return d6; } operator int() const { return 9; } };
struct Q6 { P6 p6; int n6; }; int f6(P6 p6) { return p6.a6 + p6.v6() * 1000; } int h6(const P6 &p6) { return p6.a6 + p6.v6() * 1000; } int k6(P6 &&p6) { return p6.a6 + p6.v6() * 1000; } int m6(P6 &p6) { p6.a6 = 7; return p6.v6(); }
int go6() { R6 r6; L6 l6; X6 x6; printf("%d %d %d %d %d %d\n", f6(r6), f6(l6), f6(x6), h6(r6), h6(l6), h6(x6)); printf("%d %d %d\n", k6(r6), m6(l6), l6.d6.a6); P6 a6 = r6, b6(l6), c6{r6}, d6 = x6; printf("%d %d %d %d\n", a6.a6, b6.a6, c6.a6, d6.a6); Q6 q6{r6, 1}; printf("%d\n", q6.p6.a6); P6 *z6 = new P6(r6); printf("%d\n", z6->a6); delete z6; a6 = r6; a6 = l6; printf("%d\n", a6.a6); const P6 &y6 = r6; printf("%d %d\n", y6.a6, y6.v6()); P6 arr6[2] = {r6, l6}; printf("%d %d\n", arr6[0].a6, arr6[1].a6); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
}
