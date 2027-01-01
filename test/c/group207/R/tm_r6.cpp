#include <type_traits>
extern "C" int printf(const char *, ...);
struct CL1{ int n1=0; constexpr CL1()=default; constexpr CL1(const CL1& o1):n1(o1.n1+1){} };
constexpr int f1(){ CL1 l1; CL1 m1=l1; return m1.n1; }
int go1(){ constexpr int a1=f1(); return a1; }
template <class T2> struct F2 { static const int v2 = 3; }; template<int N2> struct Q2 { template <class T2> Q2 operator*(T2) const { return {}; } template <class T2> T2 operator->*(T2 t2) const { return t2 + N2; } };
struct S2{int k2;}; template<class T2> struct W2{ T2* p2; int& operator->*(int T2::* m2) const {return p2->*m2;} int operator->*(int (T2::*)()) { return 5; } };
struct M2 { int k2; int f2() { return 1; } };
int go2(){ S2 s2{1}; W2<S2> w2{&s2}; (w2->*&S2::k2)=9; M2 m2{4}; W2<M2> x2{&m2}; return s2.k2 * 10 + (x2->*&M2::k2) + (x2->*&M2::f2) + (Q2<3>()->*2); }
template<class T3> struct O3{ template<class U3> struct M3{ template<class V3> struct I3{ static int f3(){return 1;} }; }; };
template<> template<> template<> struct O3<int>::M3<int>::I3<int>{ static int f3(){return 7;} };
template<> template<> template <class V3> struct O3<char>::M3<int>::I3{ static int f3(){return 8;} };
int go3(){ return O3<int>::M3<int>::I3<int>::f3() * 100 + O3<char>::M3<int>::I3<int>::f3() * 10 + O3<long>::M3<int>::I3<int>::f3() + O3<int>::M3<int>::I3<char>::f3(); }
template<class T4, int N4> struct S4{ T4 t4[N4]; S4(const T4(&a4)[N4]){ for(int i4=0;i4<N4;i4++) t4[i4]=a4[i4]; } }; template<class A4, class B4> struct P4{ A4 a4; B4 b4; };
int go4(){ S4<P4<int,bool>,2> p4({{1,true},{2,false}}); S4<int, 3> q4({4, 5, 6}); return p4.t4[1].a4 * 10 + q4.t4[2]; }
template<class A5, class B5> struct P5{ A5 a5; B5 b5; }; struct Q5 { int a5; bool b5; };
template<class T5, int N5> struct S5{ T5 t5[N5]; S5(const T5(&a5)[N5]){ for(int i5=0;i5<N5;i5++) t5[i5]=a5[i5]; } };
int go5(){ S5<P5<int,bool>,2> p5({{1,true},{2,false}}); return p5.t5[1].a5 * 10; }
struct Q6 { int a6; bool b6; }; struct S6{ Q6 t6[2]; S6(const Q6(&a6)[2]){ for(int i6=0;i6<2;i6++) t6[i6]=a6[i6]; } };
int go6(){ S6 p6({{1,true},{2,false}}); S6 q6{{{3,true},{4,false}}}; return p6.t6[1].a6 * 10 + q6.t6[1].a6; }
struct Q7 { int a7; bool b7; }; int f7(const Q7(&a7)[2]){ return a7[1].a7; } template <int N7> int g7(const Q7(&a7)[N7]) { return a7[N7 - 1].a7 + N7; } template <class T7, int N7> int h7(const T7(&a7)[N7]) { return a7[N7 - 1] + N7; }
int go7(){ return f7({{1,true},{2,false}}) * 10 + g7({{1,true},{2,false}, {5, true}}) + h7({1, 2, 3}); }
struct U8{ int n8; int a8; };
template<class A8> struct L8{ A8 v8; constexpr L8(const A8& x8):v8(x8){} }; template<class A8> constexpr L8<A8> mk8(A8 a8){ return L8<A8>(a8); }
struct R8{ static constexpr auto f8=mk8(&U8::n8); }; constexpr auto g8=mk8(&U8::n8); constexpr L8<int U8::*> h8(&U8::n8); constexpr L8<int U8::*> k8(&U8::a8);
int go8(){ U8 u8{3,5}; return u8.*(R8::f8.v8) + u8.*(g8.v8) * 10 + (u8.*(h8.v8)) + u8.*(k8.v8) + (h8.v8 == nullptr); }
struct Q9 { int a9; bool b9; };
template<class T9, int N9> struct S9{ T9 t9[N9]; S9(const T9(&a9)[N9]){ for(int i9=0;i9<N9;i9++) t9[i9]=a9[i9]; } };
int go9(){ S9<Q9,2> p9({{1,true},{2,false}}); return p9.t9[1].a9 * 10; }
template<class A10, class B10> struct P10{ A10 a10; B10 b10; };
template<class T10> struct S10{ T10 t10[2]; S10(const T10(&a10)[2]){ for(int i10=0;i10<2;i10++) t10[i10]=a10[i10]; } };
int go10(){ S10<int> p10({3, 4}); return p10.t10[1] * 10; }
template<class A11, class B11> struct P11{ A11 a11; B11 b11; };
struct S11{ P11<int, bool> t11[2]; S11(const P11<int, bool>(&a11)[2]){ for(int i11=0;i11<2;i11++) t11[i11]=a11[i11]; } };
int go11(){ S11 p11({{1,true},{2,false}}); return p11.t11[1].a11 * 10; }
template<class A12, class B12> struct P12{ A12 a12; B12 b12; };
template<class T12, int N12> struct S12{ int k12; S12(const T12(&a12)[N12]){ k12 = a12[1].a12; } };
int go12(){ S12<P12<int,bool>,2> p12({{1,true},{2,false}}); return p12.k12 * 10; }
struct U13{ int n13; int a13; };
template<class A13> struct L13{ A13 v13; constexpr L13(const A13& x13):v13(x13){} };
int go13(){ L13<int U13::*> h13(&U13::n13); L13<int U13::*> k13(&U13::a13); U13 u13{3, 5}; return u13.*(h13.v13) * 10 + u13.*(k13.v13); }
struct U14{ int n14; int a14; int f14() { return 6; } };
template<class A14> struct L14{ A14 v14; L14(const A14& x14):v14(x14){} }; template <class T14> int g14(const T14 &t14) { U14 u14{3, 4}; return u14.*t14; }
int go14(){ L14<int (U14::*)()> h14(&U14::f14); U14 u14{3, 5}; const auto &r14 = &U14::a14; return (u14.*(h14.v14))() * 10 + g14(&U14::n14) + u14.*r14; }
struct U15{ int n15; int a15; };
template<class A15> struct L15{ A15 v15; constexpr L15(const A15& x15):v15(x15){} };
constexpr L15<int U15::*> h15(&U15::n15); constexpr L15<int U15::*> k15(&U15::a15);
int go15(){ U15 u15{3,5}; return u15.*(h15.v15) * 10 + u15.*(k15.v15) + (h15.v15 == nullptr); }
struct U16{ int n16; int a16; };
template<class A16> struct L16{ A16 v16; constexpr L16(const A16& x16):v16(x16){} }; template<class A16> constexpr L16<A16> mk16(A16 a16){ return L16<A16>(a16); }
constexpr auto g16=mk16(&U16::n16); int go16(){ U16 u16{3,5}; return u16.*(g16.v16); }
struct U17{ int n17; int a17; };
template<class A17> struct L17{ A17 v17; constexpr L17(const A17& x17):v17(x17){} }; template<class A17> constexpr L17<A17> mk17(A17 a17){ return L17<A17>(a17); }
struct R17{ static constexpr auto f17=mk17(&U17::n17); }; int go17(){ U17 u17{3,5}; return u17.*(R17::f17.v17); }
struct U18{ int n18; int a18; };
constexpr int U18::*p18 = &U18::n18; constexpr int U18::*q18 = nullptr; struct Z18 { int U18::*a18; int U18::*b18; int U18::*c18[2]; }; constexpr Z18 z18{&U18::n18, nullptr, {&U18::a18, &U18::n18}}; constexpr int get18(int U18::*m18) { U18 u18{7, 8}; return m18 == nullptr ? 1 : u18.*m18; }
int go18(){ U18 u18{3,5}; static_assert(get18(p18) == 7 && get18(q18) == 1 && get18(z18.a18) == 7 && get18(z18.b18) == 1 && z18.c18[1] == p18); return u18.*p18 * 10 + (q18 == nullptr) + u18.*z18.a18 + (z18.b18 == nullptr) * 100 + u18.*(z18.c18[1]); }
template<class A19, class B19> struct P19{ A19 a19; B19 b19; }; int f19(const P19<int, bool>(&a19)[2]){ return a19[1].a19; }
int go19(){ return f19({{1,true},{2,false}}) * 10; }
template<class A20, class B20> struct P20{ A20 a20; B20 b20; }; struct S20 { int k20; S20(const P20<int, bool>(&a20)[2]) : k20(a20[1].a20) { } };
int go20(){ S20 s20({{1,true},{2,false}}); return s20.k20 * 10; }
struct Q21 { int a21; bool b21; int g21() { return a21; } }; struct S21 { int k21; S21(const Q21(&a21)[2]) : k21(a21[1].a21) { } };
int go21(){ S21 s21({{1,true},{2,false}}); return s21.k21 * 10; }
struct Q22 { int a22; bool b22; int g22() { return a22; } }; struct S22 { int k22; S22(const Q22(&a22)[2]) : k22(a22[1].a22) { } };
int go22(){ S22 s22{{{1,true},{2,false}}}; S22 t22 = S22({{3, true}, {4, false}}); S22 *p22 = new S22({{5, true}, {6, false}}); int r22 = p22->k22; delete p22; return s22.k22 * 10 + t22.k22 + r22; }
struct Q23 { int a23; Q23(int a23) : a23(a23) { } }; struct S23 { int k23; S23(const Q23(&a23)[2]) : k23(a23[1].a23) { } };
int go23(){ S23 s23({1, 2}); S23 t23({{3}, {4}}); return s23.k23 * 10 + t23.k23; }
struct SV24 { int n24; };
consteval SV24 f24(){ SV24 v24{3}; return v24; }
constexpr auto ps24=f24(); constexpr SV24 pt24 = f24(); constexpr SV24 g24() { SV24 v24{4}; return v24; } constexpr auto pu24 = g24();
int go24(){ return ps24.n24 + pt24.n24 * 10 + f24().n24 + pu24.n24; }
struct SV25 { int n25; };
constexpr SV25 g25() { SV25 v25{4}; return v25; } constexpr auto pu25 = g25();
int go25(){ return pu25.n25; }
struct SV26 { int n26; };
consteval SV26 f26(){ SV26 v26{3}; return v26; }
constexpr SV26 pt26 = f26(); 
int go26(){ return pt26.n26; }
struct SV27 { int n27; };
consteval SV27 f27(){ return {3}; }
constexpr SV27 pt27 = f27(); constexpr auto pa27 = f27();
int go27(){ constexpr auto x27 = f27(); SV27 y27 = f27(); auto z27 = f27(); return pt27.n27 + pa27.n27 * 10 + x27.n27 + y27.n27 + z27.n27; }
struct SV28 { int n28; int m28[2]; };
consteval SV28 f28(int k28){ SV28 v28{k28, {1, 2}}; v28.m28[1] += k28; return v28; } consteval int h28(SV28 s28) { return s28.n28 + s28.m28[1]; }
int go28(){ constexpr auto x28 = f28(3); SV28 y28 = f28(4); auto z28 = f28(5); return x28.n28 + y28.m28[1] * 10 + z28.n28 + h28(f28(6)) + h28(x28); }
enum class E29 { a29, b29 }; consteval char c29() { return 'a'; } consteval E29 e29() { return E29::b29; } consteval double d29(int k29) { return k29 * 1.5; } consteval bool b29() { return true; } consteval long l29() { return 5; } consteval unsigned char u29() { return 200; } consteval const char *s29() { return "abc"; } int g29(char) { return 1; } int g29(int) { return 2; } int g29(long) { return 3; }
struct P29 { int x29; double y29; char z29[3]; }; consteval P29 p29(int k29) { P29 r29{k29, k29 * 0.5, {'x', 'y', 0}}; r29.x29++; return r29; } struct Q29 { int v29; constexpr Q29(int k29) : v29(k29 * 2) {} constexpr int get29() const { return v29; } consteval Q29 twice29() const { return Q29(v29); } }; consteval Q29 q29() { return Q29(3); }
int go29() { static_assert(std::is_same_v<decltype(c29()), char>); auto x29 = c29(); static_assert(sizeof(x29) == 1); auto z29 = e29(); int r29 = g29(c29()) + g29(l29()) * 10 + (d29(3) == 4.5) * 100; r29 += p29(4).x29 + (p29(4).y29 == 2.0) + p29(1).z29[1] - 'y' + q29().get29() + q29().twice29().get29() + b29() + (u29() == 200) + s29()[1] - 'b' + (z29 == E29::b29); constexpr Q29 k29 = q29().twice29(); return r29 - 100 + k29.v29; }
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
}
