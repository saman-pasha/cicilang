#include <array>
extern "C" int printf(const char *, ...);
template<int N1> struct Str1 { char d1[N1]{}; constexpr Str1(const char(&s1)[N1]){ for(int i1=0;i1<N1;i1++) d1[i1]=s1[i1]; } };
template<Str1 A1, class T1> struct F1 { T1 v1; };
template<class... B1> struct R1 : B1... {};
template<Str1 A1, class T1> T1 get1(const F1<A1,T1>& f1){ return f1.v1; }
int go1(){ R1<F1<"x",int>,F1<"yy",char>> r1{{1},{'A'}}; return get1<"x">(r1) + (get1<"yy">(r1) == 'A') * 10; }
template<int N2, class T2> struct F2 { T2 v2; };
template<class... B2> struct R2 : B2... {};
template<int A2, class T2> T2 get2(const F2<A2,T2>& f2){ return f2.v2; }
int go2(){ R2<F2<1,int>,F2<2,char>> r2{{1},{'A'}}; return get2<1>(r2) + (get2<2>(r2) == 'A') * 10; }
template<int N3> struct Str3 { char d3[N3]{}; constexpr Str3(const char(&s3)[N3]){ for(int i3=0;i3<N3;i3++) d3[i3]=s3[i3]; } };
template<Str3 A3, class T3> struct F3 { T3 v3; };
template<Str3 A3, class T3> T3 get3(const F3<A3,T3>& f3){ return f3.v3; }
int go3(){ F3<"x",int> r3{1}; return get3<"x">(r3); }
struct K4 { int a4, b4; };
template<K4 A4, class T4> struct F4 { T4 v4; };
template<class... B4> struct R4 : B4... {};
template<K4 A4, class T4> T4 get4(const F4<A4,T4>& f4){ return f4.v4; }
int go4(){ R4<F4<K4{1, 2},int>,F4<K4{2, 3},char>> r4{{1},{'A'}}; return get4<K4{1, 2}>(r4) + (get4<K4{2, 3}>(r4) == 'A') * 10; }
template<int N5> struct Str5 { char d5[N5]{}; constexpr Str5(const char(&s5)[N5]){ for(int i5=0;i5<N5;i5++) d5[i5]=s5[i5]; } };
template<Str5 A5, class T5> struct F5 { T5 v5; };
template<Str5 A5, class T5> T5 get5(const F5<A5,T5>& f5){ return f5.v5; }
int go5(){ F5<"x",int> a5{1}; return get5<"x">(a5); }
template<int N6> struct Str6 { char d6[N6]{}; constexpr Str6(const char(&s6)[N6]){ for(int i6=0;i6<N6;i6++) d6[i6]=s6[i6]; } };
template<Str6 A6, class T6> struct F6 { T6 v6; };
template<class... B6> struct R6 : B6... {};
template<Str6 A6, class T6> T6 get6(const F6<A6,T6>& f6){ return f6.v6; }
int go6(){ R6<F6<"x",int>> r6{{1}}; return get6<"x">(r6); }
template<int N7, class T7> struct F7 { T7 v7; };
template<class... B7> struct R7 : B7... {};
template<int A7, class T7> T7 get7(const F7<A7,T7>& f7){ return f7.v7; }
int go7(){ R7<F7<1,int>,F7<2,char>> r7{{1},{'A'}}; return get7<1>(r7); }
struct S2_8 { int k8; }; template<S2_8 N8, class T8> struct F8 { T8 v8; };
template<class... B8> struct R8 : B8... {};
template<S2_8 A8, class T8> T8 get8(const F8<A8,T8>& f8){ return f8.v8; }
int go8(){ R8<F8<S2_8{1},int>,F8<S2_8{2},char>> r8{{1},{'A'}}; return get8<S2_8{1}>(r8); }
template<class T9> struct Bx9 { T9 v9; };
template<Bx9<int> B9> struct Q9 { static constexpr int k9=B9.v9; };
template<Bx9<char> B9> constexpr int kk9=B9.v9;
int go9(){ return Q9<Bx9<int>{4}>::k9 * 10 + kk9<Bx9<char>{'a'}> - 90; }
template<std::array<int, 2> A10> constexpr int s10() { return A10[0] * 10 + A10[1]; } template <std::array<char, 2> C10, int N10> struct Z10 { static constexpr int k10 = C10[N10]; };
int go10(){ return s10<std::array<int, 2>{3, 4}>() + (Z10<std::array<char, 2>{'a', 'b'}, 1>::k10 == 'b'); }
template<class T11> struct Bx11 { T11 v11; }; template <class T11> concept Big11 = sizeof(T11) > 2; template <class T11, class U11> concept Same11 = sizeof(T11) == sizeof(U11);
template<Bx11<int> B11, Big11 T11, Same11<int> U11> struct Q11 { static constexpr int k11=B11.v11 + sizeof(T11) + sizeof(U11); };
template <class T11, Bx11<T11> B11> constexpr int f11() { return B11.v11; }
int go11(){ return Q11<Bx11<int>{4}, long, float>::k11 + f11<int, Bx11<int>{5}>(); }
template<class T12> struct Bx12 { T12 v12; }; Bx12<int> g12{5};
template <class T12, Bx12<T12> *B12> int f12() { return B12->v12; }
int go12(){ return f12<int, &g12>(); }
template<class T13> struct Bx13 { T13 v13; };
template <class T13, Bx13<T13> B13> constexpr int f13() { return B13.v13; }
int go13(){ return f13<int, Bx13<int>{5}>(); }
template<class T14> struct Bx14 { T14 v14; };
template <class T14, Bx14<T14> B14> struct Q14 { static const int k14 = B14.v14; };
int go14(){ return Q14<int, Bx14<int>{5}>::k14; }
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
}
