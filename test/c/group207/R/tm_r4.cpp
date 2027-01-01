extern "C" int printf(const char *, ...);
template<class T1> struct O1{ template<class U1> struct M1{ template<class V1> struct I1{ static int f1(){return 1;} }; }; };
template<> template<> template<> struct O1<int>::M1<int>::I1<int>{ static int f1(){return 7;} };
int go1(){ return O1<int>::M1<int>::I1<int>::f1() * 10 + O1<int>::M1<int>::I1<char>::f1(); }
template<class T2> struct O2{ template<class U2> struct M2{ template<class V2> struct I2{ static int f2(){return 1;} }; }; };
template<> template<> template <class V2> struct O2<char>::M2<int>::I2{ static int f2(){return 8;} };
int go2(){ return O2<char>::M2<int>::I2<int>::f2() * 10 + O2<long>::M2<int>::I2<int>::f2(); }
template<class T3> struct O3{ template<class U3> struct M3{ static int f3(){return 1;} }; };
template<> template<> struct O3<int>::M3<int>{ static int f3(){return 7;} };
template<> template<class U3> struct O3<char>::M3{ static int f3(){return 3;} };
int go3(){ return O3<int>::M3<int>::f3() * 10 + O3<int>::M3<char>::f3() + O3<char>::M3<int>::f3() * 100 - 300; }
template<class T4> struct O4{ template<class U4> struct M4{ template<class V4> static int f4(V4){return 1;} }; };
template<> template<> template<> int O4<int>::M4<int>::f4<int>(int) {return 7;}
int go4(){ return O4<int>::M4<int>::f4(1) * 10 + O4<int>::M4<int>::f4('a') + O4<int>::M4<char>::f4(1); }
template<class T5> struct O5{ template<class U5> struct M5{ template<class V5> static int v5; }; }; template<class T5> template<class U5> template<class V5> int O5<T5>::M5<U5>::v5 = 1;
template<> template<> template<> int O5<int>::M5<int>::v5<int> = 7;
int go5(){ return O5<int>::M5<int>::v5<int> * 10 + O5<int>::M5<int>::v5<char> + O5<int>::M5<char>::v5<int>; }
template<class T6> struct O6{ template<class U6> struct M6{ template<class V6> struct I6{ int f6(); static int s6; I6(); ~I6(); int k6; template <class W6> int g6(W6); }; }; }; int n6 = 0;
template<class T6> template<class U6> template<class V6> int O6<T6>::M6<U6>::I6<V6>::f6() { return sizeof(T6) * 100 + sizeof(U6) * 10 + sizeof(V6); }
template<class T6> template<class U6> template<class V6> int O6<T6>::M6<U6>::I6<V6>::s6 = sizeof(V6) + sizeof(T6);
template<class T6> template<class U6> template<class V6> O6<T6>::M6<U6>::I6<V6>::I6() : k6(sizeof(U6)) { }
template<class T6> template<class U6> template<class V6> O6<T6>::M6<U6>::I6<V6>::~I6() { n6 += sizeof(V6); }
template<class T6> template<class U6> template<class V6> template <class W6> int O6<T6>::M6<U6>::I6<V6>::g6(W6) { return sizeof(W6) + sizeof(T6); }
int go6(){ int a6; { O6<char>::M6<short>::I6<int> x6; a6 = x6.f6() + x6.s6 + x6.k6 + x6.g6('a'); } return a6 - 100 + n6; }
template<class T7> struct O7{ template<class U7> struct M7{ template<class V7> static int f7(V7){return 1;} int g7() { return 1; } static int s7; }; }; template<class T7> template<class U7> int O7<T7>::M7<U7>::s7 = 1;
template<> template<> int O7<int>::M7<int>::g7() {return 7;}
template<> template<> int O7<int>::M7<int>::s7 = 8;
int go7(){ return O7<int>::M7<int>().g7() * 10 + O7<int>::M7<int>::s7 + O7<int>::M7<char>().g7() + O7<int>::M7<char>::s7; }
template<class T8> struct O8{ template<class U8> struct M8{ template<class V8> static int f8(V8){return 1;} }; };
template<> template<> template<class V8> int O8<int>::M8<int>::f8(V8) {return 7;}
int go8(){ return O8<int>::M8<int>::f8(1) * 10 + O8<int>::M8<int>::f8('a') + O8<int>::M8<char>::f8(1); }
template<class T9> struct O9{ template<class U9> struct M9{ template<class V9> struct I9{ static int f9(){return 1;} }; }; };
template<> template<> template<> int O9<int>::M9<int>::I9<int>::f9() {return 7;}
int go9(){ return O9<int>::M9<int>::I9<int>::f9() * 10 + O9<int>::M9<int>::I9<char>::f9() + O9<int>::M9<char>::I9<int>::f9(); }
template<class T10> struct O10{ template<class U10> struct M10{ template<class V10> struct I10{ static int f10(){return 1;} }; }; };
template<class T10> template<class U10> template<class V10> struct O10<T10>::M10<U10>::I10<V10 *>{ static int f10(){return 7;} };
int go10(){ return O10<int>::M10<int>::I10<int>::f10() * 10 + O10<int>::M10<int>::I10<char *>::f10() + O10<int>::M10<char>::I10<int>::f10(); }
template<class T11> struct O11{ template<class U11> struct M11; template<class U11> struct K11 { template <class V11> struct I11; }; };
template<class T11> template<class U11> struct O11<T11>::M11 { template <class V11> struct I11 { static int f11() { return 3; } }; }; template<class T11> template<class U11> template <class V11> struct O11<T11>::K11<U11>::I11 { static int f11() { return sizeof(V11) + sizeof(U11) + sizeof(T11); } };
int go11(){ return O11<int>::M11<int>::I11<int>::f11() * 10 + O11<int>::K11<int>::I11<char *>::f11(); }
template<class T12> struct O12 { template <class V12> static int v12; }; template<class T12> template<class V12> int O12<T12>::v12 = sizeof(T12) + sizeof(V12);
int go12(){ return O12<int>::v12<char>; }
template<class T13> struct O13 { template <class V13> static int v13; }; template<class T13> template<class V13> int O13<T13>::v13 = 1; template <> template <> int O13<int>::v13<char> = 9; template <> template <class V13> int O13<char>::v13 = 5;
int go13(){ return O13<int>::v13<char> * 10 + O13<int>::v13<int> + O13<char>::v13<int>; }
template<class T14> struct O14{ template<class U14> struct M14{ template<class V14> static int v14; }; }; template<class T14> template<class U14> template<class V14> int O14<T14>::M14<U14>::v14 = 1;
int go14(){ return O14<int>::M14<int>::v14<char>; }
struct O15{ template<class U15> struct M15{ template<class V15> static int v15; }; }; template<class U15> template<class V15> int O15::M15<U15>::v15 = 1; template <> template <> int O15::M15<int>::v15<int> = 4;
int go15(){ return O15::M15<int>::v15<char> + O15::M15<int>::v15<int>; }
template<class T16> struct O16 { struct N16 { template <class V16> static int v16; }; }; template<class T16> template<class V16> int O16<T16>::N16::v16 = 3;
int go16(){ return O16<int>::N16::v16<char>; }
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
}
