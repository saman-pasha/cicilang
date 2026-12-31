extern "C" int printf(const char *, ...);
template<class T1> int over1(const T1&){return 1;} template<class T1> int over1(T1*const&){return 2;} template<class T1> int w1(const T1&){return 1;} template<class T1> int w1(const T1 *){return 2;} template <class T1> int z1(T1 &) { return 5; } template <class T1> int z1(T1 *) { return 6; } template <class T1> int y1(T1) { return 7; } template <class T1> int y1(T1 *) { return 8; }
int go1(){ int a1[2]; int *p1 = a1; const char *s1 = "a"; return over1("a") + over1(p1) * 10 + over1(a1) * 100 + w1("a") - w1(s1) + z1("b") - z1(a1) + y1("c") + y1(p1) - over1(s1); }
template<class...F2> struct ov2:F2...{using F2::operator()...;};
int go2(){ auto o2=ov2{[](int a2){return a2;},[](const char*){return 7;}}; return o2(3)+o2("a"); }
struct B3 { int b3; }; struct C3 { int c3; }; template <class T3, class U3> struct D3 : B3 { T3 t3; U3 u3; }; template <class T3> struct E3 : T3 { int k3; };
int go3() { D3 d3{{1}, 2, 'a'}; D3 f3{1, 2.5, 3}; E3 e3{C3{4}, 5}; return d3.b3 + d3.t3 + sizeof(d3.u3) + sizeof(f3.t3) + e3.c3 + e3.k3; }
struct Ex4{int k4; explicit Ex4(int x4):k4(x4){}};
template<class T4> struct O4{ T4 v4{}; O4()=default; O4(int t4):v4(t4){} };
int go4(){ O4<Ex4> e4(5); O4<int> i4; return e4.v4.k4 + i4.v4; }
template<class T5> int over5(const T5&){return 1;} template<class T5> int over5(T5*const&){return 2;}
int go5(){ int a5[2]; int *p5 = a5; const char *s5 = "a"; return over5("a") + over5(p5) * 10 + over5(a5) * 100 - over5(s5); }
template<class T6> int w6(const T6&){return 1;} template<class T6> int w6(const T6 *){return 2;} template <class T6> int z6(T6 &) { return 5; } template <class T6> int z6(T6 *) { return 6; } template <class T6> int y6(T6) { return 7; } template <class T6> int y6(T6 *) { return 8; }
int go6(){ int a6[2]; int *p6 = a6; const char *s6 = "a"; return w6("a") * 2 + w6(s6) + z6("b") * 3 - z6(a6) + y6("c") + y6(p6); }
template <class T7> int q7(T7 *&&) { return 1; } template <class T7> int q7(T7 &&) { return 2; } template <class T7> int r7(T7 *const &) { return 3; } int r7(...) { return 4; }
int go7() { int a7[2]; int *p7 = a7; return q7(a7) + q7(p7) * 4 + q7(+a7) * 16 + r7(a7) * 64 - r7(p7); }
struct B8 { int b8; }; template <class T8, class U8> struct D8 : B8 { T8 t8; U8 u8; };
int go8() { D8 d8{{1}, 2, 'a'}; return d8.b8 + d8.t8 + sizeof(d8.u8); }
struct B9 { int b9; }; template <class T9, class U9> struct D9 : B9 { T9 t9; U9 u9; };
int go9() { D9 f9{1, 2.5, 3}; return f9.b9 + sizeof(f9.t9) + f9.u9; }
struct C10 { int c10; }; template <class T10> struct E10 : T10 { int k10; };
int go10() { E10 e10{C10{4}, 5}; return e10.c10 + e10.k10; }
struct C11 { int c11; }; struct D11 { int d11; }; template <class... T11> struct E11 : T11... { };
int go11() { E11 e11{C11{4}, D11{5}}; return e11.c11 + e11.d11; }
template<class...F12> struct ov12:F12...{using F12::operator()...;};
int go12(){ auto o12=ov12{[](int a12){return a12;},[](const char*){return 7;}}; return o12(3)+o12("a"); }
template<class...F13> struct ov13:F13...{using F13::operator()...;};
int go13(){ ov13 o13{[](int a13){return a13;},[](const char*){return 7;}}; return o13(3)+o13("a"); }
template <class T14> struct A14 { int a14[2]; T14 t14; }; struct P14 { int x14, y14; }; template <class T14> struct Q14 { P14 p14; T14 t14; };
int go14() { A14 x14{1, 2, 3.5}; A14 y14{{1, 2}, 'a'}; Q14 z14{1, 2, 2.5f}; Q14 w14{P14{1, 2}, 3L}; return sizeof(x14.t14) + sizeof(y14.t14) * 10 + sizeof(z14.t14) + sizeof(w14.t14) + x14.a14[1] + z14.p14.y14; }
template <class T15> struct A15 { T15 t15; int k15 = 5; };
int go15() { A15 x15{1.5}; A15 y15{2, 3}; return sizeof(x15.t15) + sizeof(y15.t15) + x15.k15 + y15.k15; }
template <class T16, int N16> struct Arr16 { T16 d16[N16]; };
int go16() { Arr16 a16{{1, 2, 3}}; return sizeof(a16) + a16.d16[2]; }
template <class T17, class U17 = int> struct A17 { T17 t17; U17 u17; };
int go17() { A17 x17{1.5}; A17 y17{2, 'a'}; A17 z17{.t17 = 1, .u17 = 2.5}; return sizeof(x17.t17) + sizeof(x17.u17) + sizeof(y17.u17) + sizeof(z17.u17); }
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
}
