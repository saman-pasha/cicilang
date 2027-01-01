extern "C" int printf(const char *, ...);
template<class T1> struct B1 {
  template<class S1> friend int g1(const S1&) requires (sizeof(S1)>sizeof(T1));
  template<class S1> requires (sizeof(S1)>sizeof(T1)) friend int g1_1(const S1&);
  template<class S1> requires (sizeof(S1)>1) friend int g2_1(const S1&);
  friend int g3_1(B1) requires (sizeof(T1) > 1);
  friend int g4_1(B1) requires (sizeof(T1) > 1) { return 0; }
  template<class S1> friend int g5_1(const S1&) requires (sizeof(S1)>sizeof(T1)) { return 1; }
  friend int g6_1(B1) requires true;
  template<class S1> requires (sizeof(S1)>1) friend struct F1;
  template<class S1> requires (sizeof(S1)>sizeof(T1)) friend struct F1_1;
};
int go1() { B1<int> b1; }
struct B2 { friend int g3_2(B2) requires true; friend int g4_2(B2) requires true { return 0; } template<class S2> friend int g2(const S2&) requires (sizeof(S2) > 1); void f2() requires true; };
int go2() { }
struct Any3{ template<class T3> constexpr operator T3() const; }; struct A0_3{}; struct A2_3{const char* s3; A0_3 z3;};
int go3(){ return requires{ A2_3{Any3{},Any3{}}; }*2+requires{ A2_3{Any3{},Any3{},Any3{}}; }; }
struct S4 { int a4; }; int k4;
int go4() { bool b4 = requires { S4{1, 2}; }; if (requires { k4.x4; }) return 1; int q4 = 2 * requires { k4.y4; }; return requires { S4{1, 2}; }; }
struct Any5 { template <class T5> constexpr operator T5() const; }; struct A0_5 { }; struct A2_5 { const char *s5; A0_5 z5; };
bool b1_5 = requires { A2_5{Any5{}, Any5{}}; }; bool b2_5 = requires { A2_5{Any5{}, Any5{}, Any5{}}; }; A2_5 a5{Any5{}, Any5{}, Any5{}};
int go5() { }
struct Any6 { template <class T6> constexpr operator T6() const; }; struct A0_6 { }; struct A2_6 { const char *s6; A0_6 z6; };
int go6() { return requires { A2_6{Any6{}, Any6{}, Any6{}}; }; }
struct Any7 { template <class T7> constexpr operator T7() const; }; struct A0_7 { }; struct A2_7 { const char *s7; A0_7 z7; };
int go7() { return 2 + requires { A2_7{Any7{}, Any7{}, Any7{}}; }; }
struct S8 { int a8; };
int go8() { return 2 + requires { S8{1, 2}; }; }
struct S9 { int a9; };
int go9() { return requires { S9{1}; } * 2 + requires { S9{1, 2}; }; }
struct S10 { int a10; }; struct C10 { operator S10() const { return {7}; } };
int go10() { S10 s10 = S10{C10{}}; return s10.a10; }
struct S11 { int a11; }; struct C11 { operator S11() const { return {7}; } operator int() const { return 8; } };
int go11() { S11 s11 = S11{C11{}}; S11 t11{C11{}}; S11 u11 = {C11{}}; return s11.a11 + t11.a11 + u11.a11 - 24; }
struct S12 { S12() = default; S12(const S12 &) = default; int a12 = 1; int b12; }; struct C12 { operator S12() const { return S12(); } };
int go12() { S12 s12 = S12{C12{}}; return s12.a12 - 1; }
struct E13 { }; struct C13 { operator E13() const { return {}; } }; struct Any13 { template <class T13> operator T13() const { return T13(); } };
int go13() { E13 e13{C13{}}; }
struct E14 { }; struct Any14 { template <class T14> operator T14() const { return T14(); } }; struct F14 { int a14; };
int go14() { F14 f14{Any14{}}; F14 g14 = F14{Any14{}}; return f14.a14 + g14.a14; }
struct E15 { }; struct Any15 { template <class T15> operator T15() const { return T15(); } };
template <class T15> concept C1_15 = requires { T15{Any15{}}; }; static_assert(!C1_15<E15>); struct B15 : E15 { }; static_assert(C1_15<B15>); struct G15 { E15 e15; }; static_assert(C1_15<G15>); union U15 { int a15; double b15; }; static_assert(C1_15<U15>);
int go15() { E15 e15{Any15{}}; }
struct E16 { }; struct D16 : E16 { }; int go16() { D16 d16; E16 e16{d16}; E16 f16 = E16{d16}; const E16 g16{e16}; E16 h16{g16}; E16 i16{E16{}}; }
struct E17 { }; struct D17 : E17 { int z17; }; int k17(E17) { return 1; } E17 r17(D17 &d17) { return d17; } int go17() { D17 d17; E17 f17 = E17(d17); E17 g17 = (E17)d17; E17 h17 = d17; E17 i17 = static_cast<E17>(d17); E17 j17 = {d17}; h17 = d17; h17 = E17(d17); return k17(d17) + k17(E17(d17)) + k17({d17}) - 3; }
struct E18 { }; struct D18 : E18 { int z18; }; int n18 = 0; D18 mk18() { n18++; return D18(); } int k18(E18) { return 1; } int go18() { E18 a18 = E18{mk18()}; E18 b18 = mk18(); E18 c18{mk18()}; k18(mk18()); k18(E18(mk18())); return n18 - 5; }
struct S19 { S19() = default; S19(const S19 &) = default; int a19 = 1; int b19; }; struct C19 { operator S19() const { return S19(); } };
int go19() { S19 s19 = S19(C19()); S19 t19 = C19(); S19 u19{C19()}; S19 v19 = S19{C19{}}; S19 w19{C19{}}; S19 x19 = {C19()}; return s19.a19 + t19.a19 + u19.a19 + v19.a19 + w19.a19 + x19.a19 - 6; }
struct S20 { explicit S20(int k20) : a20(k20) { } int a20; }; struct C20 { operator S20() const { return S20(4); } }; struct S2_20 { S2_20(const S2_20 &o20) : a20(o20.a20) { } S2_20(S2_20 &&o20) : a20(o20.a20 + 1) { } explicit S2_20(int k20) : a20(k20) { } int a20; }; struct C2_20 { operator S2_20() const { return S2_20(4); } S2_20 q20{5}; operator S2_20 &() { return q20; } };
int go20() { S20 s20{C20()}; S20 t20 = S20{C20{}}; C2_20 c20; const C2_20 cc20; S2_20 u20{cc20}; S2_20 v20{C2_20()}; return s20.a20 + t20.a20 - 8 + (u20.a20 < 4) + (v20.a20 < 4); }
int main() { return 0; }
