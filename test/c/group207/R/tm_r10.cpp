extern "C" int printf(const char *, ...);
template<class T1> T1& dv1(); template<class T1> concept C1=requires(T1 t1){ t1.a1()!=t1.b1(); }; template<class T1> concept D1=requires(T1 t1){ !t1.b1(); }; template<class T1> concept E1=requires(T1 t1){ t1.a1()==t1; };
struct N1{ int a1(); void b1(); int c1(int); }; template <class T1> concept F1 = requires(T1 t1) { t1.c1(t1.b1()); }; template <class T1> concept G1 = requires(T1 t1) { (int)t1.b1(); }; template <class T1> concept H1 = requires(T1 t1) { t1.b1() ? 1 : 2; }; template <class T1> concept I1 = requires(T1 t1) { t1.b1(), 1; }; template <class T1> concept J1 = requires(T1 t1) { (void)t1.b1(); }; template <class T1> concept K1 = requires(T1 t1) { t1.a1() ? t1.b1() : t1.b1(); }; template <class T1> concept L1 = requires(T1 t1, int x1) { x1 = t1.b1(); }; template <class T1> concept M1 = requires(T1 t1) { t1.b1(); };
int go1(){ return C1<N1> + 2 * D1<N1> + 4 * E1<N1> + 8 * F1<N1> + 16 * G1<N1> + 32 * H1<N1> + 64 * I1<N1> + (J1<N1> ? 128 : 0) + K1<N1> + 2 * L1<N1> + 4 * M1<N1>; }
template<class T2> concept C1_2=sizeof(T2)>=4;
struct A2{ template<C1_2 U2> int g2(U2); template<class U2> int g2(U2); };
template<C1_2 U2> int A2::g2(U2){return 1;} template<class U2> int A2::g2(U2){return 0;}
int go2(){ A2 a2; return a2.g2(1) * 10 + a2.g2('c'); }
template<class T3> concept C1_3=sizeof(T3)>=4;
struct A3{ template<C1_3 U3> int g3(U3); template<class U3> int g3(U3); template <class U3> requires (sizeof(U3) == 1) int h3(U3); template <class U3> requires (sizeof(U3) == 4) int h3(U3); template <class U3> int k3(U3) requires C1_3<U3>; template <class U3> int k3(U3) requires (!C1_3<U3>); };
template<C1_3 U3> int A3::g3(U3){return 1;} template<class U3> int A3::g3(U3){return 0;} template <class U3> requires (sizeof(U3) == 1) int A3::h3(U3) { return 1; } template <class U3> requires (sizeof(U3) == 4) int A3::h3(U3) { return 4; } template <class U3> int A3::k3(U3) requires C1_3<U3> { return 5; } template <class U3> int A3::k3(U3) requires (!C1_3<U3>) { return 6; }
int go3(){ A3 a3; return a3.g3(1) * 10 + a3.g3('c') + a3.h3(1) + a3.h3('a') + a3.k3(1) * a3.k3('a'); }
template<class T4> concept C1_4=sizeof(T4)>=4;
template <class T4> struct A4{ template<C1_4 U4> int g4(U4); template<class U4> int g4(U4); };
template <class T4> template<C1_4 U4> int A4<T4>::g4(U4){return 1;} template <class T4> template<class U4> int A4<T4>::g4(U4){return 0;}
int go4(){ A4<int> a4; return a4.g4(1) * 10 + a4.g4('c'); }
struct G5{ template<int N5> int operator()(){return N5;} template <class T5> int operator()(T5 t5, int k5) { return sizeof(T5) * k5; } template <int N5> int operator[](int i5) { return N5 + i5; } template <int N5> int operator+(int k5) { return N5 * k5; } }; int go5(){ G5 g5; return g5.operator()<5>() + g5.operator()<char>('a', 2) + g5.operator[]<3>(1) + g5.operator+<2>(7); }
struct G6{ template<int N6> int operator()(){return N6;} int f6() { return operator()<4>() + this->operator()<5>(); } }; int go6(){ G6 g6; G6 *p6 = &g6; return p6->operator()<6>() + g6.f6() + g6.template operator()<1>(); }
template<class... A7> consteval int nf7(){ return sizeof...(A7); }
template<int... N7> consteval int sm7(){ return (0 + ... + N7); }
template<class... A7> consteval int ng7(A7... a7){ return sizeof...(a7) + sizeof...(A7); }
template<class... A7> constexpr int nh7(){ if constexpr (sizeof...(A7) > 1) return sizeof...(A7); else return 100; }
int go7(){ return nf7<int>() + nf7<>() * 10 + sm7<1, 2, 3>() + ng7(1, 'c') + nh7<int, int>() + nh7<int>(); }
template<class T8> auto ct8=[](auto&&... a8) requires requires{ T8(a8...); } { return T8(a8...); }; struct Pt8{ int x8,y8; Pt8(int a8,int b8):x8(a8),y8(b8){} };
int go8(){ return ct8<Pt8>(3,4).y8; }
template<class T9> auto ct9=[](auto... a9) { return T9(a9...); }; struct Pt9{ int x9,y9; Pt9(int a9,int b9):x9(a9),y9(b9){} };
int go9(){ return ct9<Pt9>(3,4).y9; }
template<class T10> auto ct10=[](auto a10) requires (sizeof(a10) == 4) { return T10(a10); };
int go10(){ return ct10<int>(3); }
struct Pt11{ int x11,y11; Pt11(int a11,int b11):x11(a11),y11(b11){} };
template<class T11> auto ct11=[](auto... a11) requires requires{ T11(a11...); } { return T11(a11...); };
int go11(){ return ct11<Pt11>(3,4).y11; }
struct Pt12{ int x12,y12; Pt12(int a12,int b12):x12(a12),y12(b12){} };
int go12(){ auto f12 = [](auto... a12) requires requires{ Pt12(a12...); } { return Pt12(a12...); }; return f12(3,4).y12; }
struct Pt13{ int x13,y13; Pt13(int a13,int b13):x13(a13),y13(b13){} };
template <class T13, class... A13> concept C13 = requires(A13... a13) { T13(a13...); };
template <class T13, class... A13> requires requires(A13... a13) { T13(a13...); } int g13(A13... a13) { return T13(a13...).y13; }
template <class T13, class... A13> int g13(A13... a13) requires (!C13<T13, A13...>) { return 100; }
int go13(){ return g13<Pt13>(3, 4) + g13<Pt13>(3) + C13<Pt13, int, int> + C13<Pt13, int>; }
struct Pt14{ int x14,y14; Pt14(int a14,int b14):x14(a14),y14(b14){} }; int two14(int, int);
template <class... A14> concept C1_14 = requires(A14... a14) { two14(a14...); };
int go14(){ return C1_14<int, int> + C1_14<int> * 2; }
struct Pt15{ int x15,y15; Pt15(int a15,int b15):x15(a15),y15(b15){} };
template <class T15, class... A15> concept C2_15 = requires { T15(A15()...); };
int go15(){ return C2_15<Pt15, int, int> + C2_15<Pt15, int> * 2; }
struct Pt16{ int x16,y16; Pt16(int a16,int b16):x16(a16),y16(b16){} };
template <class T16, class... A16> concept C3_16 = requires(A16... a16) { T16(a16...); };
int go16(){ return C3_16<Pt16, int, int> + C3_16<Pt16, int> * 2; }
struct Pt17{ int x17,y17; Pt17(int a17,int b17):x17(a17),y17(b17){} };
template <class T17, class... A17> concept C4_17 = requires(A17... a17) { T17{a17...}; };
int go17(){ return C4_17<Pt17, int, int> + C4_17<Pt17, int> * 2; }
struct Pt18{ int x18,y18; Pt18(int a18,int b18):x18(a18),y18(b18){} };
template <class T18, class... A18> requires requires(A18... a18) { T18(a18...); } int g18(A18... a18) { return T18(a18...).y18; }
int go18(){ return g18<Pt18>(3, 4); }
struct Pt19{ int x19,y19; Pt19(int a19,int b19):x19(a19),y19(b19){} };
template <class T19, class... A19> int g19(A19... a19) requires requires { T19(a19...); } { return T19(a19...).y19; }
int go19(){ return g19<Pt19>(3, 4); }
struct Pt20{ int x20,y20; Pt20(int a20,int b20):x20(a20),y20(b20){} };
template <class T20, class... A20> constexpr bool v20 = requires(A20... a20) { T20(a20...); };
int go20(){ return v20<Pt20, int, int> + v20<Pt20, int> * 2; }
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
}
