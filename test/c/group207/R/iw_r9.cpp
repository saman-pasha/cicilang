extern "C" int printf(const char *, ...);
struct P1 { int a1, b1; constexpr P1(int x1, int y1) : a1(x1), b1(y1) {} };
struct A1 { P1 e1[2]; }; struct M1 { A1 e1; };
int go1() { constexpr M1 m1{P1{1, 2}, P1{3, 4}}; static_assert(m1.e1.e1[1].b1 == 4); printf("%d\n", m1.e1.e1[0].b1); return 0; }
struct P2 { int a2, b2; constexpr P2(int x2, int y2) : a2(x2), b2(y2) {} }; struct A2 { P2 e2[2]; int n2; }; struct M2 { A2 e2[2]; int k2; };
constexpr M2 m2{P2{1, 2}, P2{3, 4}, 5, P2{6, 7}, P2{8, 9}, 10, 11}; static_assert(m2.e2[1].e2[1].b2 == 9 && m2.e2[0].n2 == 5 && m2.k2 == 11); int go2() { return m2.e2[1].e2[0].a2 - 6; }
struct A3 { double r3; };
struct B3 { double w3, h3; };
template <class U3> U3 &&dv3();
template <class T3, class U3, class = void> struct ok3 { static constexpr int v3 = 0; };
template <class T3, class U3> struct ok3<T3, U3, decltype(void(T3{dv3<U3>()}))> { static constexpr int v3 = 1; };
int go3() { return ok3<A3, B3>::v3; }
struct A4 { double r4; };
struct B4 { double w4, h4; };
template <class U4> U4 &&dv4();
template <class T4> struct Arr4 { T4 t4[1]; };
template <class T4, class U4, class = void> struct ok4 { static constexpr int v4 = 0; };
template <class T4, class U4> struct ok4<T4, U4, decltype(void(Arr4<T4>{{dv4<U4>()}}))> { static constexpr int v4 = 1; };
int go4() { return ok4<A4, B4>::v4; }
struct A5 { int r5; };
struct B5 { int w5; };
template <class U5> U5 &&dv5();
template <class T5> struct H5 { T5 t5; };
template <class T5, class U5, class = void> struct ok5 { static constexpr int v5 = 0; };
template <class T5, class U5> struct ok5<T5, U5, decltype(void(H5<T5>{dv5<U5>()}))> { static constexpr int v5 = 1; };
int go5() { return ok5<A5, B5>::v5; }
struct A6 { double r6; }; struct B6 { double w6, h6; }; struct C6 { int a6, b6; }; struct S6 { C6 c6; int k6; }; struct G6 { G6(int); int q6; }; struct K6 { G6 g6; int z6; }; enum class E6 { X6 };
template <class U6> U6 &&dv6(); template <class...> using V6 = void; void takes6(A6); void takes2_6(S6); void tc6(const char *);
template <class T6, class AL6, class = void> struct ok0_6 { static constexpr int v6 = 0; };
template <class... Us6> struct L6 { }; template <class T6, class... Us6> struct ok0_6<T6, L6<Us6...>, V6<decltype(T6{dv6<Us6>()...})>> { static constexpr int v6 = 1; };
template <class T6, class... Us6> constexpr int ok6 = ok0_6<T6, L6<Us6...>>::v6;
template <class U6, class = void> struct arg6 { static constexpr int v6 = 0; }; template <class U6> struct arg6<U6, V6<decltype(takes6({dv6<U6>()}))>> { static constexpr int v6 = 1; };
template <class T6, class U6, class = void> struct nw6 { static constexpr int v6 = 0; }; template <class T6, class U6> struct nw6<T6, U6, V6<decltype(new T6{dv6<U6>()})>> { static constexpr int v6 = 1; };
template <class T6, class U6, class = void> struct na6 { static constexpr int v6 = 0; }; template <class T6, class U6> struct na6<T6, U6, V6<decltype(new T6[1]{dv6<U6>()})>> { static constexpr int v6 = 1; };
int go6() {
  static_assert(ok6<A6, double> && ok6<A6, float> && !ok6<A6, int> && !ok6<A6, long double> && !ok6<A6, B6> && ok6<A6, A6> && ok6<A6, const A6 &> && !ok6<A6, double, double>);
  static_assert(ok6<C6, int, int> && ok6<C6, short> && !ok6<C6, long, int> && !ok6<C6, int, int, int> && ok6<C6> && ok6<S6, int, int, int> && ok6<S6, C6, int> && !ok6<S6, C6, int, int> && !ok6<S6, int, int, int, int> && !ok6<S6, B6>);
  static_assert(ok6<K6, int, int> && ok6<K6, G6> && !ok6<K6, const char *> && !ok6<C6, const char *> && !ok6<C6, E6> && !ok6<int, double> && ok6<int, short> && !ok6<int *, int> && ok6<const char *, char *>);
  static_assert(arg6<double>::v6 && !arg6<int>::v6 && !arg6<B6>::v6 && arg6<A6 &>::v6 && nw6<A6, double>::v6 && !nw6<A6, int>::v6 && !nw6<A6, B6>::v6 && nw6<int, int>::v6 && !nw6<int, double>::v6 && na6<A6, double>::v6 && !na6<A6, B6>::v6 && na6<A6, A6>::v6 && !na6<int, double>::v6); return 0; }
struct A7 { double r7; }; struct B7 { double w7, h7; };
template <class U7> U7 &&dv7(); template <class...> using V7 = void; void takes7(A7);
template <class U7, class = void> struct arg7 { static constexpr int v7 = 0; }; template <class U7> struct arg7<U7, V7<decltype(takes7({dv7<U7>()}))>> { static constexpr int v7 = 1; };
int go7() { static_assert(arg7<double>::v7 && !arg7<int>::v7 && !arg7<B7>::v7 && arg7<A7 &>::v7); return 0; }
struct A8 { double r8; }; struct B8 { double w8, h8; };
template <class U8> U8 &&dv8(); template <class...> using V8 = void; void takes8(A8);
template <class U8, class = void> struct arg8 { static constexpr int v8 = 0; }; template <class U8> struct arg8<U8, V8<decltype(takes8({dv8<U8>()}))>> { static constexpr int v8 = 1; };
int go8() { return arg8<double>::v8 + 2 * arg8<int>::v8 + 4 * arg8<B8>::v8 + 8 * arg8<A8 &>::v8; }
struct A9 { double r9; }; struct B9 { double w9, h9; };
template <class U9> U9 &&dv9(); template <class...> using V9 = void; void takes9(A9);
template <class U9, class = void> struct arg9 { static constexpr int v9 = 0; }; template <class U9> struct arg9<U9, V9<decltype(takes9({dv9<U9>()}))>> { static constexpr int v9 = 1; };
int go9() { return 16 * arg9<int>::v9 + arg9<double>::v9; }
struct A10 { double r10; }; template <class T10, class U10> U10 &&dv10(); template <class...> using V10 = void;
template <class T10, class U10, class = void> struct ok10 { static constexpr int v10 = 0; }; template <class T10, class U10> struct ok10<T10, U10, V10<decltype(T10{dv10<T10, U10>()})>> { static constexpr int v10 = 1; };
int go10() { return ok10<A10, const A10 &>::v10 + 2 * ok10<int, double>::v10 + 4 * ok10<int, short>::v10 + 8 * ok10<A10, const A10>::v10 + 16 * ok10<int, int>::v10; }
template <class T11> T11 f11() { return T11{} + T11{1}; } int go11() { return f11<int>() + (int)f11<double>() + f11<char>() - 3; }
struct A12 { double r12; }; struct B12 { double w12, h12; };
template <class U12> U12 &&dv12(); template <class...> using V12 = void; void takes12(A12);
template <class U12, class = void> struct arg12 { static constexpr int v12 = 0; }; template <class U12> struct arg12<U12, V12<decltype(takes12({dv12<U12>()}))>> { static constexpr int v12 = 1; };
template <class T12, class U12, class = void> struct nw12 { static constexpr int v12 = 0; }; template <class T12, class U12> struct nw12<T12, U12, V12<decltype(new T12{dv12<U12>()})>> { static constexpr int v12 = 1; };
int go12() { static_assert(arg12<double>::v12 && nw12<A12, double>::v12); return 0; }
struct A13 { double r13; }; struct B13 { double w13, h13; };
template <class U13> U13 &&dv13(); template <class...> using V13 = void; void takes13(A13);
template <class U13, class = void> struct arg13 { static constexpr int v13 = 0; }; template <class U13> struct arg13<U13, V13<decltype(takes13({dv13<U13>()}))>> { static constexpr int v13 = 1; };
int go13() { static_assert(arg13<double>::v13 && !arg13<int>::v13 && !arg13<B13>::v13 && arg13<A13 &>::v13); return 0; }
struct A14 { double r14; }; struct S14 { int k14; }; template <class U14> U14 &&dv14(); template <class...> using V14 = void; void takes14(A14); void takes2_14(S14);
template <class U14, class = void> struct arg14 { static constexpr int v14 = 0; }; template <class U14> struct arg14<U14, V14<decltype(takes14({dv14<U14>()}))>> { static constexpr int v14 = 1; };
int go14() { static_assert(arg14<double>::v14); return 0; }
struct A15 { double r15; }; template <class U15> U15 &&dv15(); template <class...> using V15 = void; void takes15(A15);
template <class T15, class AL15, class = void> struct ok0_15 { static constexpr int v15 = 0; }; template <class... Us15> struct L15 { }; template <class T15, class... Us15> struct ok0_15<T15, L15<Us15...>, V15<decltype(T15{dv15<Us15>()...})>> { static constexpr int v15 = 1; };
template <class U15, class = void> struct arg15 { static constexpr int v15 = 0; }; template <class U15> struct arg15<U15, V15<decltype(takes15({dv15<U15>()}))>> { static constexpr int v15 = 1; };
int go15() { static_assert(arg15<double>::v15); return 0; }
struct A16 { double r16; }; struct B16 { double w16, h16; }; struct C16 { int a16, b16; }; struct S16 { C16 c16; int k16; }; struct G16 { G16(int); int q16; }; struct K16 { G16 g16; int z16; }; enum class E16 { X16 };
template <class U16> U16 &&dv16(); template <class...> using V16 = void; void takes16(A16); void takes2_16(S16); void tc16(const char *);
template <class T16, class AL16, class = void> struct ok0_16 { static constexpr int v16 = 0; };
template <class... Us16> struct L16 { }; template <class T16, class... Us16> struct ok0_16<T16, L16<Us16...>, V16<decltype(T16{dv16<Us16>()...})>> { static constexpr int v16 = 1; };
template <class T16, class... Us16> constexpr int ok16 = ok0_16<T16, L16<Us16...>>::v16;
template <class U16, class = void> struct arg16 { static constexpr int v16 = 0; }; template <class U16> struct arg16<U16, V16<decltype(takes16({dv16<U16>()}))>> { static constexpr int v16 = 1; };
template <class T16, class U16, class = void> struct nw16 { static constexpr int v16 = 0; }; template <class T16, class U16> struct nw16<T16, U16, V16<decltype(new T16{dv16<U16>()})>> { static constexpr int v16 = 1; };
template <class T16, class U16, class = void> struct na16 { static constexpr int v16 = 0; }; template <class T16, class U16> struct na16<T16, U16, V16<decltype(new T16[1]{dv16<U16>()})>> { static constexpr int v16 = 1; };
int go16() {
  static_assert(arg16<double>::v16, "0");
  static_assert(!arg16<int>::v16, "1");
  static_assert(!arg16<B16>::v16, "2");
  static_assert(arg16<A16 &>::v16, "3");
  static_assert(nw16<A16, double>::v16, "4");
  static_assert(!nw16<A16, int>::v16, "5");
  static_assert(!nw16<A16, B16>::v16, "6");
  static_assert(nw16<int, int>::v16, "7");
  static_assert(!nw16<int, double>::v16, "8");
  static_assert(na16<A16, double>::v16, "9");
  static_assert(!na16<A16, B16>::v16, "10");
  static_assert(na16<A16, A16>::v16, "11");
  static_assert(!na16<int, double>::v16, "12"); return 0; }
template <class T17> struct Un17; template <> struct Un17<struct Km17> { static constexpr int k17 = 1000; }; template <class V17> int to17() { return Un17<V17>::k17; }
int go17() { return to17<Km17>() - 1000 + Un17<Km17>::k17 - 1000; }
template <class T18> struct Un18 { static constexpr int k18 = 1; }; template <class V18> int to18() { return Un18<V18>::k18; }
int go18() { return to18<struct Km18>() - 1 + Un18<class Kn18>::k18 - 1; }
template <auto F19> struct Fn19 { constexpr int operator()(int a19) const { return F19(a19); } };
int go19() { return Fn19<[](int a19) { return a19 * 2; }>{}(6) - 12; return 0; }
template <auto F20> struct Fn20 { constexpr int operator()(int a20) const { return F20(a20); } }; using D20 = Fn20<[](int a20) { return a20 * 2; }>;
int go20() { Fn20<[](int a20) { return a20 * 3; }> f20; return D20{}(6) - 12 + f20(1) - 3; }
int f1_21(int a21) { return a21 * 2; } template <auto F21> struct Fn21 { constexpr int operator()(int a21) const { return F21(a21); } };
int go21() { return Fn21<f1_21>{}(6) - 12; }
template <auto F22> struct Fn22 { constexpr int operator()(int a22) const { return F22(a22); } };
int go22() { auto x22 = Fn22<[](int a22) { return a22 * 2; }>{}; return x22(6) - 12; }
template <auto F23> struct Fn23 { constexpr int operator()(int a23) const { return F23(a23); } };
int go23() { int k23 = Fn23<[](int a23) { return a23 * 2; }>()(6); return k23 - 12; }
template <auto F24> constexpr int ap24(int a24) { return F24(a24); }
int go24() { return ap24<[](int a24) { return a24 * 2; }>(6) - 12; return 0; }
template <auto F25> struct Fn25 { int k25 = 3; constexpr int operator()(int a25) const { return F25(a25); } };
int go25() { (void)Fn25<[](int a25) { return a25 * 2; }>{}; return 0; }
template <auto F26> struct Fn26 { int k26 = 3; constexpr int operator()(int a26) const { return F26(a26); } };
int go26() { return Fn26<[](int a26) { return a26 * 2; }>{}.k26 - 3; return 0; }
template <auto F27> struct Fn27 { int k27 = 3; constexpr int operator()(int a27) const { return F27(a27); } };
int go27() { return sizeof(Fn27<[](int a27) { return a27 * 2; }>) - 4; return 0; }
template <auto F28> struct Fn28 { int k28 = 3; constexpr int operator()(int a28) const { return F28(a28); } };
int go28() { return Fn28<[] { return 2; }>().k28 - 3; return 0; }
template <class T29> struct Fn29 { int k29 = 3; };
int go29() { return Fn29<decltype([](int a29) { return a29 * 2; })>{}.k29 - 3; return 0; }
template <auto F30> struct Fn30 { int k30 = 3; static constexpr int v30 = F30(1); };
int go30() { return Fn30<[](int a30) { return a30 * 2; }>::v30 - 2; return 0; }
template <class T31> struct Ar31 { T31 a31[4]; constexpr T31 &operator[](int i31) { return a31[i31]; } constexpr const T31 &operator[](int i31) const { return a31[i31]; } constexpr T31 *begin() { return a31; } constexpr T31 *end() { return a31 + 4; } };
template <class T31> constexpr auto lut31 = [] { Ar31<T31> a31{}; T31 v31 = 1; for (auto& x31 : a31) { x31 = v31; v31 *= 2; } return a31; }();
int go31() { static_assert(lut31<int>[3] == 8); return lut31<int>[2] - 4 + (int)lut31<double>[2] - 4; }
struct V32 { int k32; V32(int a32, int b32) : k32(a32 + b32) {} }; struct Q32 { int k32; template <class F32> Q32(F32 f32) : k32(f32(1).k32) {} }; struct W32 { Q32 q32; W32 many32() const { int run32 = 3; return {[r32 = run32](int s32) { return V32(s32, r32); }}; } };
int go32() { W32 w32{[](int s32) { return V32(s32, 1); }}; return w32.many32().q32.k32 - 4; }
struct V33 { int k33; V33(int a33, int b33) : k33(a33 + b33) {} }; struct Q33 { int k33; template <class F33> Q33(F33 f33) : k33(f33(1).k33) {} }; struct W33 { Q33 q33; }; W33 many33() { int run33 = 3; return {[r33 = run33](int s33) { return V33(s33, r33); }}; }
int go33() { return many33().q33.k33 - 4; }
struct V34 { int k34; V34(int a34, int b34) : k34(a34 + b34) {} }; struct Q34 { int k34; template <class F34> Q34(F34 f34) : k34(f34(1)) {} }; struct W34 { Q34 q34; }; W34 many34() { int run34 = 3; return {[r34 = run34](int s34) { return r34 + s34; }}; }
int go34() { return many34().q34.k34 - 4; }
struct V35 { int k35; V35(int a35, int b35) : k35(a35 + b35) {} }; struct Q35 { int k35; template <class F35> Q35(F35 f35) : k35(f35(1).k35) {} }; struct P35 { Q35 run35; int z35() const { return 3; } P35 many35() const { return {[r35 = z35()](int s35) { return V35(s35, r35); }}; } };
int go35() { P35 p35{[](int x35) { return V35(x35, 4); }}; return p35.many35().run35.k35 - 4; }
template <class T36, class U36> struct Pr36 { T36 first36; U36 second36; }; template <class T36> struct Ve36 { T36 *p36; int n36; Ve36(const T36 &a36) : p36(nullptr), n36(a36) { } };
template <class T36> struct P36 { T36 v36; P36<Ve36<T36>> many36() const { return {{v36}}; } template <class U36> friend P36<Pr36<T36, U36>> op36(P36 a36, P36<U36> b36) { return {{a36.v36, b36.v36}}; } };
int go36() { P36<int> p36{3}; return op36(p36, p36).v36.second36 - 3; }
template <class T37> struct Ar37 { T37 a37[4]; constexpr T37 &operator[](int i37) { return a37[i37]; } constexpr const T37 &operator[](int i37) const { return a37[i37]; } constexpr T37 *begin() { return a37; } constexpr T37 *end() { return a37 + 4; } };
template <class T37> constexpr Ar37<T37> lut37 = [] { Ar37<T37> a37{}; T37 v37 = 1; for (auto& x37 : a37) { x37 = v37; v37 *= 2; } return a37; }();
int go37() { static_assert(lut37<int>[3] == 8); return lut37<int>[2] - 4; }
template <class T38> struct Ar38 { T38 a38[4]; constexpr T38 &operator[](int i38) { return a38[i38]; } constexpr const T38 &operator[](int i38) const { return a38[i38]; } constexpr T38 *begin() { return a38; } constexpr T38 *end() { return a38 + 4; } };
template <class T38> constexpr Ar38<T38> mk38() { Ar38<T38> a38{}; T38 v38 = 1; for (auto& x38 : a38) { x38 = v38; v38 *= 2; } return a38; } template <class T38> constexpr auto lut38 = mk38<T38>();
int go38() { static_assert(lut38<int>[3] == 8); return lut38<int>[2] - 4; }
template <class T39> constexpr auto two39 = T39(2) * 2; template <class T39> constexpr auto pr39 = [](T39 a39) { return a39 + 1; }; template <int N39> constexpr auto sq39 = N39 * N39; struct Q39 { int a39, b39; }; template <int N39> constexpr auto qq39 = Q39{N39, N39 + 1}; template <class T39> auto cnt39 = T39{};
int go39() { static_assert(two39<int> == 4 && sq39<3> == 9 && qq39<4>.b39 == 5 && pr39<int>(3) == 4); cnt39<int>++; cnt39<int> += 2; return (int)two39<double> - 4 + cnt39<int> - 3 + qq39<1>.a39 - 1; }
template <class T40> struct Ve40 { T40 *p40; int n40; static_assert(sizeof(T40) > 0); };
template <class T40> struct P40 { T40 v40; Ve40<T40> w40; template <class U40> friend P40<U40> operator&(P40 a40, P40<U40> b40) { return b40; } };
int go40() { P40<int> p40{3}; return (p40 & p40).v40 - 3; }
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
  printf(" = %d\n", go37());
  printf(" = %d\n", go38());
  printf(" = %d\n", go39());
  printf(" = %d\n", go40());
}
