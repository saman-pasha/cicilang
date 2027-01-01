extern "C" int printf(const char *, ...);
struct S1 { int n1; ~S1() {} S1(int k1) : n1(k1) {} S1(const S1 &o1) : n1(o1.n1) {} }; 
int go1() { auto add1 = [](S1 a1) { return [a1](const char *b1) { return [a1, b1](const char *c1) { return a1.n1 + b1[0] + c1[0]; }; }; }; return add1(1)("b")("c") - 198; }
struct S2 { int n2; ~S2() {} S2(int k2) : n2(k2) {} S2(const S2 &o2) : n2(o2.n2) {} }; 
int go2() { auto add2 = [](S2 a2) { return [a2](const char *b2) { return [a2, b2](const char *c2) { return a2.n2 + b2[0] + c2[0]; }; }; }; auto l2 = add2(1)("b"); return l2("c") - 198; }
struct S3 { int n3; }; 
int go3() { auto add3 = [](S3 a3) { return [a3](const char *b3) { return [a3, b3](const char *c3) { return a3.n3 + b3[0] + c3[0]; }; }; }; return add3(S3{1})("b")("c") - 198; }
struct S4 { int n4; ~S4() {} S4(int k4) : n4(k4) {} S4(const S4 &o4) : n4(o4.n4) {} }; 
int go4() { auto add4 = [](const char *b4) { S4 a4{1}; return [a4, b4](const char *c4) { return a4.n4 + b4[0] + c4[0]; }; }; return add4("b")("c") - 198; }
struct S5 { int n5; ~S5() {} S5(int k5) : n5(k5) {} S5(const S5 &o5) : n5(o5.n5) {} }; 
int go5() { auto add5 = [](const char *b5) { S5 a5{1}; return [a5, b5](const char *c5) { return a5.n5 + b5[0] + c5[0]; }; }; char w5[2] = {'b', 0}; return add5(w5)("c") - 198; }
struct P6 { int a6, b6; };
int go6() { auto f6 = [](const auto& x6) { if constexpr (sizeof(x6) == 4) return 1; else { auto& [k6, e6] = x6; return k6 + e6; } }; auto g6 = []<class T6>(T6 x6) { if constexpr (sizeof(T6) == 4) { return 1; } else { for (const auto &[a6, b6] : x6) return a6 + b6; return 0; } }; if constexpr (sizeof(int) == 4) { return f6(3) + f6(P6{1, 2}) - 4 + g6(1) - 1; } else { auto [m6, n6] = P6{1, 2}; return m6 + n6; } return 0; }
template <int N7> struct Str7 { char d7[N7]{}; constexpr Str7(const char (&s7)[N7]) { for (int i7 = 0; i7 < N7; ++i7) d7[i7] = s7[i7]; } };
template <Str7 F7, class T7> struct Field7 { T7 value; static constexpr char c7 = F7.d7[0]; };
int get(Field7<"id", int> f7) { return f7.value; }
int go7() { auto t7 = Field7<"ab", int>{2}; return get(Field7<"id", int>{7}) - 7 + t7.value - 2 + Field7<"b", int>().value + (Field7<"b", int>::c7 - 'b'); }
struct M8 { int a8; constexpr M8(int x8) : a8(x8) {} constexpr int at8() const { return a8; } };
constexpr M8 c8({5});
static_assert(c8.at8() == 5);
struct A8 { int a8, b8; }; struct Q8 { int s8; constexpr Q8(A8 x8) : s8(x8.a8 * 10 + x8.b8) {} }; constexpr Q8 q8({4, 2}); static_assert(q8.s8 == 42); constexpr Q8 q2_8{{4, 3}}; static_assert(q2_8.s8 == 43); constexpr Q8 q3_8 = {{4, 4}}; static_assert(q3_8.s8 == 44);
int go8() { constexpr M8 d8({6}); static_assert(d8.a8 == 6); constexpr Q8 e8({1, 2}); static_assert(e8.s8 == 12); return d8.at8() - 6; }
struct Q9 { int a9, b9; bool operator==(const Q9 &) const = default; }; template <Q9 q9> struct Pt9 { int k9 = q9.a9; int f9() const { return q9.b9; } }; template <auto V9, class T9> struct Two9 { T9 t9; };
int go9() { auto p9 = Pt9<Q9{1, 2}>{}; auto r9 = Two9<Q9{3, 4}, int>{5}; return p9.k9 - 1 + Pt9<Q9{1, 2}>().f9() - 2 + r9.t9 - 5 + Pt9<Q9{.a9 = 3, .b9 = 1}>{}.k9 - 3 + (Two9<'c', int>{2}.t9 - 2); }
struct M10 { int a10; constexpr M10(int x10) : a10(x10) {} constexpr int at10() const { return a10; } }; constexpr M10 c10({5}); static_assert(c10.at10() == 5); int go10() { return 0; }
struct M11 { int a11; constexpr M11(int x11) : a11(x11) {} constexpr int at11() const { return a11; } }; constexpr M11 c11{{5}}; static_assert(c11.at11() == 5); int go11() { return 0; }
struct A12 { int a12, b12; }; struct Q12 { int s12; constexpr Q12(A12 x12) : s12(x12.a12 * 10 + x12.b12) {} }; constexpr Q12 q12({4, 2}); static_assert(q12.s12 == 42); int go12() { return 0; }
struct A13 { int a13, b13; }; struct Q13 { int s13; constexpr Q13(A13 x13) : s13(x13.a13 * 10 + x13.b13) {} }; constexpr Q13 q2_13{{4, 3}}; static_assert(q2_13.s13 == 43); int go13() { return 0; }
struct A14 { int a14, b14; }; struct Q14 { int s14; constexpr Q14(A14 x14) : s14(x14.a14 * 10 + x14.b14) {} }; constexpr Q14 q3_14 = {{4, 4}}; static_assert(q3_14.s14 == 44); int go14() { return 0; }
struct A15 { int a15, b15; }; struct Q15 { int s15; constexpr Q15(A15 x15) : s15(x15.a15 * 10 + x15.b15) {} }; int go15() { constexpr Q15 e15({1, 2}); static_assert(e15.s15 == 12); return 0; }
struct M16 { int a16; constexpr M16(int x16) : a16(x16) {} constexpr int at16() const { return a16; } }; int go16() { constexpr M16 d16({6}); static_assert(d16.a16 == 6); return 0; }
struct A17 { int v17; }; template <class F17> int call17(F17 f17) { A17 *p17 = nullptr; return f17(p17, 9); }
int go17() { return call17([](A17 *a17, int k17) { return a17 == 0L ? k17 : 0; }) - 9; return 0; }
struct A18 { int v18; }; template <class F18> int call18(F18 f18) { A18 *p18 = nullptr; return f18(p18, 9); }
int go18() { return call18([](A18 *a18, int k18) { return a18 == nullptr ? k18 : 0; }) - 9; return 0; }
struct A19 { int v19; }; template <class F19> int call19(F19 f19) { return f19(3, 9); }
int go19() { return call19([](int a19, int k19) { return a19 == 3 ? k19 : 0; }) - 9; return 0; }
struct A20 { int v20; }; template <class F20> int call20(F20 f20) { return f20(3, 9); }
int go20() { return call20([](int a20, int k20) { return a20 == (long)3 ? k20 : 0; }) - 9; return 0; }
struct A21 { int v21; }; template <class F21> int call21(F21 f21) { return f21(3, 9); }
int go21() { return call21([](int a21, int k21) { return a21 == (long)3 ? k21 : 7; }) - 9; return 0; }
template<class T8_22> auto ct8_22=[](auto&&... a8_22) requires requires{ T8_22(a8_22...); } { return T8_22(a8_22...); }; struct Pt8_22{ int x8_22,y8_22; Pt8_22(int a8_22,int b8_22):x8_22(a8_22),y8_22(b8_22){} };
template <class T22> constexpr auto inc22 = [](T22 x22) { return x22 + 1; }; template <class T22> auto mk22 = inc22<T22>; template <int N22> constexpr auto add22 = [](int x22) { return x22 + N22; };
int go22() { printf("%d %d %d %d\n", ct8_22<Pt8_22>(3,4).y8_22, inc22<int>(3), mk22<int>(4), add22<5>(1)); return 0; }
template <class T23> struct W23 { T23 t23; template <class U23 = T23, class = decltype(U23())> W23() : t23() {} }; struct V23 { int k23; template <class... A23> V23(A23 &&...a23) : k23(sizeof...(a23)) {} };
int go23() { const W23<int> w23; const V23 v23; printf("%d %d\n", w23.t23, v23.k23); return 0; }
template <class T24, int N24> struct Sp24 { int n24; template <int M24> Sp24(T24 (&a24)[M24]) : n24(M24) {} }; template <class T24> int cnt24(Sp24<T24, 0> s24) { return s24.n24; }
template <class T24> struct Sq24 { int n24; template <int M24> Sq24(const T24 (&a24)[M24]) : n24(M24) {} }; template <class T24> int cn2_24(Sq24<T24> s24) { return s24.n24; } template <class T24, class U24> int cn3_24(Sq24<T24> s24, U24 u24) { return s24.n24 + u24; }
int go24() { int c24[2]{1, 1}; return cnt24<int>(c24) - 2 + cn2_24<int>(c24) - 2 + cn3_24<int>(c24, 1) - 3; }
struct It25 { int i25 = 0; }; template <class T25> concept A25 = requires { ::new T25; }; template <A25 I25> struct R25 { I25 b25; };
struct M25 { R25<It25> all25() { return {It25{1}}; } }; int go25() { M25 m25; return m25.all25().b25.i25 - 1; }
struct It26 { int i26 = 0; }; template <class T26> concept A26 = requires { T26{}; }; template <A26 I26> struct R26 { I26 b26; };
struct M26 { R26<It26> all26() { return {It26{1}}; } }; int go26() { M26 m26; return m26.all26().b26.i26 - 1; }
struct It27 { int i27 = 0; }; template <class T27> concept A27 = __is_constructible(T27); template <A27 I27> struct R27 { I27 b27; };
struct M27 { R27<It27> all27() { return {It27{1}}; } }; int go27() { M27 m27; return m27.all27().b27.i27 - 1; }
struct It28 { int i28 = 0; }; template <class T28> concept A28 = requires { T28(); }; template <A28 I28> struct R28 { I28 b28; };
struct M28 { R28<It28> all28() { return {It28{1}}; } }; int go28() { M28 m28; return m28.all28().b28.i28 - 1; }
struct It29 { int i29 = 0; }; template <class T29> concept A29 = requires(T29 t29) { t29.i29; }; template <A29 I29> struct R29 { I29 b29; };
struct M29 { R29<It29> all29() { return {It29{1}}; } }; int go29() { M29 m29; return m29.all29().b29.i29 - 1; }
struct C30 { int k30 = 0; C30(int x30) : k30(x30) {} C30(const C30 &o30) : k30(o30.k30) {} }; struct A30 { C30 e30[2]; }; int f30(A30 a30) { return a30.e30[0].k30 + a30.e30[1].k30; }
int go30() { return f30(A30{1, 2}) - 3; }
struct C31 { int k31 = 0; C31(int x31) : k31(x31) {} C31(const C31 &o31) : k31(o31.k31) {} }; struct A31 { C31 e31[2]; }; int f31(A31 a31) { return a31.e31[0].k31 + a31.e31[1].k31; }
int go31() { return f31(A31{{1, 2}}) - 3; }
struct C32 { int k32 = 0; C32(int x32) : k32(x32) {} C32(const C32 &o32) : k32(o32.k32) {} }; struct A32 { C32 e32[2]; }; int f32(A32 a32) { return a32.e32[0].k32 + a32.e32[1].k32; }
int go32() { return f32({1, 2}) - 3; }
struct C33 { int k33 = 0; C33(int x33) : k33(x33) {} C33(const C33 &o33) : k33(o33.k33) {} }; struct A33 { C33 e33[2]; }; int f33(const A33 &a33) { return a33.e33[0].k33 + a33.e33[1].k33; }
int go33() { return f33(A33{1, 2}) - 3 + A33{1, 2}.e33[1].k33 - 2; }
struct C34 { int k34 = 0; C34(int x34) : k34(x34) {} }; struct A34 { C34 e34; C34 g34; }; int f34(const A34 &a34) { return a34.e34.k34 + a34.g34.k34; }
int go34() { return f34(A34{1, 2}) - 3 + A34{1, 2}.g34.k34 - 2; }
struct C35 { int k35 = 0; C35(int x35) : k35(x35) {} C35(const C35 &o35) : k35(o35.k35) { printf("cc "); } C35(C35 &&o35) : k35(o35.k35) { o35.k35 = -1; printf("mc "); } }; struct A35 { C35 e35[2]; }; struct B35 { A35 a35; int z35; };
int go35() { A35 x35{1, 2}; A35 z35 = x35; printf("| "); A35 w35 = static_cast<A35 &&>(x35); printf("| "); B35 b35{{1, 2}, 3}; B35 c35 = b35; B35 d35(c35); printf("| "); B35 e35 = static_cast<B35 &&>(b35); printf("%d\n", e35.a35.e35[1].k35 + b35.a35.e35[0].k35); return 0; }
struct N36 { int k36; N36 *l36; }; struct T36 { N36 *root36; static N36 **slot36(N36 *&r36, int k36) { N36 **p36 = &r36; while (*p36 && (*p36)->k36 != k36) p36 = &(*p36)->l36; return p36; } bool has36(int k36) { N36 **s36 = slot36(root36, k36); return *s36 != nullptr; } };
int go36() { N36 a36{1, nullptr}, b36{2, &a36}; T36 t36{&b36}; printf("%d%d\n", t36.has36(1), t36.has36(3)); return 0; }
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
  printf(" = %d\n", go22());
  printf(" = %d\n", go23());
  printf(" = %d\n", go24());
  printf(" = %d\n", go25());
  printf(" = %d\n", go26());
  printf(" = %d\n", go27());
  printf(" = %d\n", go28());
  printf(" = %d\n", go29());
  printf(" = %d\n", go30());
  printf(" = %d\n", go31());
  printf(" = %d\n", go32());
  printf(" = %d\n", go33());
  printf(" = %d\n", go34());
  printf(" = %d\n", go35());
  printf(" = %d\n", go36());
}
