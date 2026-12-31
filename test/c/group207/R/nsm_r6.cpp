extern "C" int printf(const char *, ...);
template<class K1> struct Map1 { struct Pair1 { K1 a1; }; int lt1(const typename Map1::Pair1&a1) const { return a1.a1; } typename Map1::Pair1 mk1(K1 k1) { typename Map1::Pair1 p1{k1}; return p1; } typedef typename Map1::Pair1 PP1; PP1 q1{4}; };
int go1(){ Map1<int> m1; return m1.lt1({1}) * 100 + m1.mk1(2).a1 * 10 + m1.q1.a1; }
int o2[]={4,5}; template<int I2> auto& nth2=o2[I2]; template<int I2> int &nt2_2=o2[I2]; template <class T2> const T2 &cr2 = o2[0]; int k2 = 3; template <class T2> T2 *pp2 = &k2;
int go2(){ nth2<1>++; nt2_2<0> += 3; return o2[1] * 10 + o2[0] + cr2<int> + *pp2<int>; }
namespace a3 { struct S3 { int v3=3; }; } namespace b3 { struct Q3 : a3::S3 { int w3 = 2; }; int g3(Q3 &q3) { a3::S3 &r3 = static_cast<Q3 &>(q3); const a3::S3 &c3 = q3; return r3.v3 + c3.v3; } }
int go3(){ b3::Q3 u3; a3::S3&r3=static_cast<b3::Q3&>(u3); r3.v3 = 5; a3::S3 *p3 = static_cast<b3::Q3 *>(&u3); return r3.v3 + p3->v3 + b3::g3(u3); }
struct A4 { template<class T4> struct R4 { template<class U4> struct Q4 { T4 t4; U4 u4; int s4(); static int z4(U4); Q4 &me4(); }; }; }; template<class T4> template<class U4> int A4::R4<T4>::Q4<U4>::s4(){ return (int)t4*10+(int)u4; } template<class T4> template<class U4> int A4::R4<T4>::Q4<U4>::z4(U4 u4){ return (int)u4; } template<class T4> template<class U4> typename A4::R4<T4>::template Q4<U4> &A4::R4<T4>::Q4<U4>::me4(){ return *this; }
int go4(){ A4::R4<int>::Q4<double> x4{1,2.5}; return x4.s4() + A4::R4<char>::Q4<int>::z4(4) + x4.me4().s4(); }
int o5[]={4,5}; template<int I5> auto& nth5=o5[I5]; template<int I5> int &nt2_5=o5[I5]; template <class T5> const T5 &cr5 = o5[0]; int k5 = 3; template <class T5> T5 *pp5 = &k5;
int go5(){ nth5<1>++; nt2_5<0> += 3; return o5[1] * 10 + o5[0] + cr5<int> + *pp5<int>; }
struct P6 { int a6, b6; }; P6 gp6{1, 2}; template <int P6::*M6> auto &fld6 = gp6.*M6; template <class T6> auto &&rr6 = T6(7); template <int I6> const auto &cc6 = gp6; int n6 = 0; int &cnt6() { n6++; return gp6.b6; } template <class T6> auto &once6 = cnt6(); int arr6[2][3] = {{1, 2, 3}, {4, 5, 6}}; template <int I6> auto &row6 = arr6[I6];
int go6(){ fld6<&P6::a6> = 5; fld6<&P6::b6> += 1; rr6<int>++; once6<int> = 9; int s6 = once6<int> + once6<int>; row6<1>[2] = 8; return gp6.a6 * 10 + cc6<0>.b6 + rr6<int> + s6 + n6 * 100 + arr6[1][2] + sizeof(row6<0>); }
namespace a7 { struct S7 { int v7=3; }; } namespace b7 { struct Q7 : a7::S7 { int w7 = 2; }; }
int go7(){ b7::Q7 u7; a7::S7&r7=static_cast<b7::Q7&>(u7); return r7.v7; }
namespace b8 { struct S8 { int v8=3; }; struct Q8 : S8 { int w8 = 2; }; }
int go8(){ b8::Q8 u8; b8::S8&r8=static_cast<b8::Q8&>(u8); return r8.v8; }
namespace b9 { struct S9 { int v9=3; }; struct Q9 : S9 { int w9 = 2; }; }
int f9(b9::S9 &s9) { return s9.v9; } int go9(){ b9::Q9 u9; b9::S9&r9=(b9::Q9&)u9; b9::S9 &q9 = *(b9::Q9 *)&u9; return r9.v9 + f9(static_cast<b9::Q9&>(u9)) + q9.v9; }
template <class T10> auto &&rr10 = T10(7);
int go10(){ rr10<int>++; return rr10<int>; }
struct P11 { int a11, b11; }; P11 gp11{1, 2}; template <int I11> const auto &cc11 = gp11;
int go11(){ return cc11<0>.b11; }
int arr12[2][3] = {{1, 2, 3}, {4, 5, 6}}; template <int I12> auto &row12 = arr12[I12];
int go12(){ row12<1>[2] = 8; return arr12[1][2] + sizeof(row12<0>); }
template <class T13> auto &&rr13 = T13(7); template <class T13> const T13 &cr13 = T13(4); template <class T13> const auto &&cq13 = T13(5);
int go13(){ rr13<int>++; return rr13<int> * 100 + cr13<int> * 10 + cq13<int>; }
struct B14 { template<class T14> static T14 tv14; }; template<class T14> T14 B14::tv14=T14(3);
int go14(){ B14::tv14<int> +=1; return B14::tv14<int>; }
struct B15 { template<class T15> static T15 tv15; template <int N15> static inline int cnt15 = N15; template <class T15> static constexpr T15 cc15 = T15(2); }; template<class T15> T15 B15::tv15=T15(3); template<> long B15::tv15<long> = 9;
int go15(){ B15::tv15<int> +=1; B15::cnt15<4>++; int *p15 = &B15::cnt15<4>; ++*p15; return B15::tv15<int> + B15::tv15<char> * 10 + B15::tv15<long> + B15::cnt15<4> * 100 + B15::cc15<int> + B15().cnt15<4>; }
template <class U16> struct C16 { template<class T16> static T16 tv16; template <int N16, class T16 = int> static T16 k16; static int m16; }; template <class V16> template<class T16> T16 C16<V16>::tv16=T16(sizeof(V16)); template <class U16> template<int M16, class R16> R16 C16<U16>::k16=R16(M16 + sizeof(U16)); template <class U16> int C16<U16>::m16 = 7;
int go16(){ C16<int>::tv16<int>++; return C16<int>::tv16<int> * 10 + C16<char>::tv16<int> + C16<char>::k16<3> * 100 + C16<int>::m16; }
namespace n17 { struct B17 { template<class T17> static T17 tv17; struct I17 { template <class T17> static const T17 cc17; }; template <class T17> static T17 *pp17; template <class T17> int get17() { return tv17<T17> + *pp17<T17>; } }; template<class T17> T17 B17::tv17=T17(3); template <class T17> const T17 B17::I17::cc17 = T17(4); int q17 = 6; template <> int *B17::pp17<int> = &q17; } template <> char n17::B17::tv17<char> = 2;
int go17(){ n17::B17::tv17<int> += 2; if (0) return *n17::B17::pp17<int>; n17::B17 b17; return b17.tv17<int> * 100 + n17::B17::tv17<char> * 10 + n17::B17::I17::cc17<int> + *n17::B17::pp17<int> + b17.get17<int>(); }
struct B18 { template <class T18> static T18 tv18; static int k18; }; template <> int B18::tv18<int> = 5; template <class T18> T18 B18::tv18<T18 *> = 4;
int go18(){ return B18::tv18<int> + B18::tv18<char *>; }
template<class T19> struct M19 { template<class U19> struct In19 { U19 u19; template<class W19> W19 cv19(W19 w19) const; int p19() const; }; };
template<class T19> template<class U19> template<class W19> W19 M19<T19>::In19<U19>::cv19(W19 w19) const { return w19+u19; } template<class T19> template<class U19> int M19<T19>::In19<U19>::p19() const { return u19 * 2; }
int go19(){ M19<int>::In19<short> i19{1}; return i19.cv19(10) + i19.p19(); }
struct A20 { template<class T20> struct R20 { template<class U20> struct Q20 { T20 t20; U20 u20; int s20(); template <class V20> V20 z20(V20 v20); Q20(T20 a20, U20 b20); static int k20; }; }; }; template<class T20> template<class U20> int A20::R20<T20>::Q20<U20>::s20(){ return (int)t20*10+(int)u20; } template<class T20> template<class U20> template <class V20> V20 A20::R20<T20>::Q20<U20>::z20(V20 v20){ return v20 + t20; } template<class T20> template<class U20> A20::R20<T20>::Q20<U20>::Q20(T20 a20, U20 b20) : t20(a20), u20(b20) { } template<class T20> template<class U20> int A20::R20<T20>::Q20<U20>::k20 = sizeof(U20);
int go20(){ A20::R20<int>::Q20<double> x20{1,2.5}; return x20.s20() + x20.z20(5) + A20::R20<int>::Q20<double>::k20; }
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
