#include <coroutine>
#include <iterator>
#include <utility>
extern "C" int printf(const char *, ...);
struct C4_1 { int i0_1; C4_1() = default; C4_1 &operator=(const C4_1 &o1) { i0_1 = o1.i0_1; printf("ca "); return *this; } }; template <class T1> struct Box1 { T1 t1; int z1 = 3; }; struct B2_1 { C4_1 t1; }; struct B3_1 { C4_1 a1[2]; };
struct D1 { C4_1 m1; D1(const C4_1 &c1) : m1(c1) { } }; struct E1 { C4_1 m1 = C4_1(); }; C4_1 g1() { C4_1 c1; c1.i0_1 = 7; return c1; } struct F1 : C4_1 { int k1; };
int go1() { C4_1 x1; x1.i0_1 = 4; Box1<C4_1> q1{x1}; B2_1 r1{x1}; B3_1 s1{x1, x1}; D1 d1(x1); E1 e1; B2_1 h1{g1()}; C4_1 ar1[2] = {x1, g1()}; F1 f1{x1, 3}; B2_1 *p1 = new B2_1{x1}; auto l1 = [x1] { return x1.i0_1; }; printf("| %d %d %d %d %d %d %d %d %d\n", q1.t1.i0_1, r1.t1.i0_1, s1.a1[1].i0_1, d1.m1.i0_1, h1.t1.i0_1, ar1[1].i0_1, f1.i0_1, p1->t1.i0_1, l1()); delete p1; return 0; }
struct Z2 { Z2() = default; Z2(Z2 &&) { printf("zmc "); } Z2 &operator=(Z2 &&) { printf("zma "); return *this; } Z2(const Z2 &) = default; Z2 &operator=(const Z2 &) = default; };
struct C3_2 : Z2 { C3_2() = default; C3_2 &operator=(const C3_2 &) = default; C3_2 &operator=(C3_2 &&) = default; }; struct C5_2 : Z2 { int k2 = 1; C5_2() = default; C5_2(const C5_2 &) = default; C5_2(C5_2 &&) = default; C5_2 &operator=(const C5_2 &) = default; C5_2 &operator=(C5_2 &&) = default; }; struct C6_2 { Z2 z2; int k2; }; struct C7_2 : Z2 { int k2; };
template <class T2> void t2() { T2 x2{}, y2{}; x2 = static_cast<T2 &&>(y2); printf("| "); x2 = T2{}; printf("| "); x2 = y2; printf("\n"); } int go2() { t2<C3_2>(); t2<C5_2>(); t2<C6_2>(); t2<C7_2>(); return 0; }
struct Z3 { Z3() = default; Z3(Z3 &&) { printf("zmc "); } Z3 &operator=(Z3 &&) { printf("zma "); return *this; } Z3(const Z3 &) = default; Z3 &operator=(const Z3 &) = default; };
struct C3_3 : Z3 { C3_3() = default; C3_3 &operator=(const C3_3 &) = default; C3_3 &operator=(C3_3 &&) = default; }; int go3() { C3_3 x3{}, y3{}; x3 = static_cast<C3_3 &&>(y3); x3 = y3; x3 = C3_3{}; printf("\n"); return 0; }
struct Z4 { Z4() = default; Z4(Z4 &&) { printf("zmc "); } Z4 &operator=(Z4 &&) { printf("zma "); return *this; } Z4(const Z4 &) = default; Z4 &operator=(const Z4 &) = default; };
struct C6_4 { Z4 z4; int k4; }; int go4() { C6_4 x4{}, y4{}; x4 = static_cast<C6_4 &&>(y4); x4 = y4; x4 = C6_4{}; printf("\n"); return 0; }
struct Z5 { Z5() = default; Z5(Z5 &&) { printf("zmc "); } Z5 &operator=(Z5 &&) { printf("zma "); return *this; } Z5(const Z5 &) = default; Z5 &operator=(const Z5 &) = default; };
struct C7_5 : Z5 { int k5; }; int go5() { C7_5 x5{}, y5{}; x5 = static_cast<C7_5 &&>(y5); x5 = y5; x5 = C7_5{}; printf("\n"); return 0; }
struct Z6 { Z6() = default; Z6(Z6 &&) { printf("zmc "); } Z6 &operator=(Z6 &&) { printf("zma "); return *this; } Z6(const Z6 &) = default; Z6 &operator=(const Z6 &) = default; };
struct C6_6 { Z6 z6; int k6; }; int go6() { C6_6 x6{}; C6_6 y6; Z6 z6{}; Z6 w6 = Z6{}; z6 = Z6(); printf("\n"); return 0; }
struct Z7 { Z7() = default; Z7(Z7 &&) { } }; struct C3_7 : Z7 { }; int go7() { C3_7 x7{}; (void)x7; return 0; }
struct Z8 { Z8() = default; Z8(Z8 &&) { } }; struct C3_8 : Z8 { C3_8() = default; }; int go8() { C3_8 x8{}; (void)x8; return 0; }
struct Z9 { Z9() = default; Z9(Z9 &&) { } int k9 = 1; }; struct C3_9 : Z9 { }; int go9() { C3_9 x9{}; (void)x9; return 0; }
struct Z10 { Z10() = default; Z10(int) { } }; struct C3_10 : Z10 { }; int go10() { C3_10 x10{}; C3_10 y10 = C3_10(); C3_10 *p10 = new C3_10{}; delete p10; (void)x10; return 0; }
template <class T11> T11 &&mv11(T11 &x11) { return static_cast<T11 &&>(x11); }
struct M11 { int k11 = 0; M11() = default; M11(const M11 &o11) : k11(o11.k11) { } M11 &operator=(const M11 &o11) { k11 = o11.k11; printf("ca "); return *this; } M11 &operator=(M11 &&o11) { k11 = o11.k11; printf("ma "); return *this; } };
struct C1_11 : M11 { C1_11() = default; C1_11(const C1_11 &) = default; C1_11 &operator=(C1_11 &&) = default; }; struct C2_11 : C1_11 { C2_11() = default; C2_11 &operator=(C2_11 &&o11) { C1_11::operator=(mv11(o11)); printf("C2ma "); return *this; } };
int go11() { C2_11 a11, b11; a11 = mv11(b11); printf("\n"); return 0; }
template <class T12> T12 &&mv12(T12 &x12) { return static_cast<T12 &&>(x12); }
struct M12 { int k12 = 0; M12() = default; M12(const M12 &o12) : k12(o12.k12) { } M12 &operator=(const M12 &o12) { k12 = o12.k12; printf("ca "); return *this; } M12 &operator=(M12 &&o12) { k12 = o12.k12; printf("ma "); return *this; } };
struct C0_12 : M12 { C0_12() = default; C0_12(const C0_12 &) = default; C0_12(C0_12 &&) = default; C0_12 &operator=(const C0_12 &) = default; }; struct C1_12 : C0_12 { C1_12() = default; C1_12 &operator=(const C1_12 &o12) { C0_12::operator=(o12); printf("C1ca "); return *this; } C1_12 &operator=(C1_12 &&o12) { C0_12::operator=(mv12(o12)); printf("C1ma "); return *this; } };
int go12() { C1_12 a12, b12; a12 = mv12(b12); a12 = b12; printf("\n"); return 0; }
template <class T13> T13 &&mv13(T13 &x13) { return static_cast<T13 &&>(x13); }
struct C0_13 { int k13 = 1; C0_13() = default; C0_13 &operator=(const C0_13 &) = default; }; struct C1_13 : C0_13 { C1_13() = default; C1_13 &operator=(const C1_13 &o13) { C0_13::operator=(o13); return *this; } C1_13 &operator=(C1_13 &&o13) { C0_13::operator=(mv13(o13)); return *this; } };
int go13() { C1_13 a13, b13; a13 = mv13(b13); a13 = b13; C0_13 c13; c13.operator=(a13); c13.C0_13::operator=(b13); c13.operator=(C0_13()); return c13.k13 - 1; }
template <class T14> T14 &&mv14(T14 &x14) { return static_cast<T14 &&>(x14); }
struct C3_14 { C3_14() = default; C3_14(const C3_14 &) = default; C3_14(C3_14 &&) = default; C3_14 &operator=(const C3_14 &o14) { printf("C3ca "); return *this; } }; struct E14 { int z14; }; struct C5_14 : E14, C3_14 { C5_14 &operator=(const C5_14 &o14) { E14::operator=(o14); C3_14::operator=(o14); return *this; } };
int go14() { C3_14 a14, b14; a14 = mv14(b14); C5_14 c14{}, d14{}; c14 = d14; printf("\n"); return 0; }
template <class T15> T15 &&mv15(T15 &x15) { return static_cast<T15 &&>(x15); }
struct Z15 { Z15() = default; Z15(Z15 &&) { printf("zmc "); } Z15 &operator=(Z15 &&) { printf("zma "); return *this; } Z15(const Z15 &) = default; Z15 &operator=(const Z15 &) = default; };
struct C1_15 : Z15 { int k15 = 0; C1_15() = default; C1_15 &operator=(const C1_15 &o15) { Z15::operator=(o15); printf("C1ca "); return *this; } C1_15 &operator=(C1_15 &&o15) { Z15::operator=(mv15(o15)); printf("C1ma "); return *this; } };
int go15() { C1_15 a15, b15; a15 = mv15(b15); a15 = b15; printf("\n"); return 0; }
template <class T16> T16 &&mv16(T16 &x16) { return static_cast<T16 &&>(x16); }
struct Z16 { Z16() = default; Z16(Z16 &&) { printf("zmc "); } Z16 &operator=(Z16 &&) { printf("zma "); return *this; } Z16(const Z16 &) = default; Z16 &operator=(const Z16 &) = default; };
struct C1_16 : Z16 { Z16 a0_16[2]; C1_16() = default; C1_16(C1_16 &&o16) : Z16(mv16(o16)) { printf("C1mc "); } }; struct C0_16 { int k16 = 2; }; struct C2_16 : Z16, C0_16 { C2_16() = default; C2_16(C2_16 &&o16) : Z16(mv16(o16)), C0_16(mv16(o16)) { printf("C2mc "); } C2_16 &operator=(C2_16 &&o16) { Z16::operator=(mv16(o16)); C0_16::operator=(mv16(o16)); return *this; } };
int go16() { C1_16 a16; C1_16 b16(mv16(a16)); C2_16 c16; C2_16 d16(mv16(c16)); d16 = mv16(c16); printf("\n"); return 0; }
struct P17 { int a17; }; namespace std { template <> struct tuple_size<P17> : integral_constant<size_t, 1> {}; }
struct S17 { int v17; }; int size(const S17& p17) { return p17.v17; } int go17() { S17 s17{3}; return size(s17) - 3 + (int)std::size("ab") - 3; }
namespace g18 { struct S0_18 { int v18; }; int size(const S0_18& p18) { return p18.v18; } }
struct S18 { int v18; }; int size(const S18& p18) { return p18.v18; } int go18() { S18 s18{3}; g18::S0_18 t18{4}; return size(s18) - 3 + (int)std::size("ab") - 3 + size(t18) - 4; }
namespace g19 { struct S0_19 { int v19; friend int size(const S0_19& p19) { return p19.v19; } }; }
struct S19 { int v19; }; int size(const S19& p19) { return p19.v19; } int go19() { S19 s19{3}; g19::S0_19 t19{4}; return size(s19) - 3 + (int)std::size("ab") - 3 + size(t19) - 4; }
namespace g20 { struct S0_20 { int v20; }; int size(const S0_20& p20) { return p20.v20; } }
int go20() { g20::S0_20 t20{4}; return (int)std::size("ab") - 3 + size(t20) - 4; }
struct P21 { int a21, b21; };
struct G21 {
  struct promise_type { P21 cur21{};
    G21 get_return_object() { return {std::coroutine_handle<promise_type>::from_promise(*this)}; }
    std::suspend_always initial_suspend() noexcept { return {}; }
    std::suspend_always final_suspend() noexcept { return {}; }
    std::suspend_always yield_value(P21 v21) { cur21 = v21; return {}; }
    void return_void() {}
    void unhandled_exception() {} };
  std::coroutine_handle<promise_type> h21; };
G21 g21() { co_yield {1, 2}; for (int i21 = 0; i21 < 2; ++i21) co_yield {i21, i21 + 5}; }
struct R21 { struct promise_type { P21 r21{}; R21 get_return_object() { return {std::coroutine_handle<promise_type>::from_promise(*this)}; } std::suspend_never initial_suspend() noexcept { return {}; } std::suspend_always final_suspend() noexcept { return {}; } void return_value(P21 v21) { r21 = v21; } void unhandled_exception() {} }; std::coroutine_handle<promise_type> h21; };
R21 r21() { co_return {3, 4}; } template <class T21> R21 r2_21(T21 x21) { co_return {x21, 9}; }
int go21() { G21 x21 = g21(); x21.h21.resume(); printf("%d\n", x21.h21.promise().cur21.b21); x21.h21.resume(); x21.h21.resume(); printf("%d\n", x21.h21.promise().cur21.b21); x21.h21.destroy(); R21 y21 = r21(); printf("%d\n", y21.h21.promise().r21.b21); y21.h21.destroy(); R21 z21 = r2_21(7); printf("%d\n", z21.h21.promise().r21.a21); z21.h21.destroy(); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
  printf(" = %d\n", go15());
  printf(" = %d\n", go16());
  printf(" = %d\n", go17());
  printf(" = %d\n", go18());
  printf(" = %d\n", go19());
  printf(" = %d\n", go20());
  printf(" = %d\n", go21());
}
