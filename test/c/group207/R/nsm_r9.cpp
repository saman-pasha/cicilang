extern "C" int printf(const char *, ...);
class S1 { protected: int im1=1; }; class C1 : public S1 { public: friend int sum1(const C1&c1){ return c1.im1; } };
int go1(){ C1 c1; return sum1(c1); }
class S2 { protected: int im2=1; int g2() { return 2; } }; class C2 : public S2 { public: friend int sum2(C2&c2); }; int sum2(C2&c2){ return c2.im2 + c2.g2(); }
int go2(){ C2 c2; return sum2(c2); }
class S3 { protected: static int st3; }; int S3::st3 = 4; class C3 : public S3 { public: friend int sum3(C3&c3); }; int sum3(C3&c3){ return C3::st3; }
int go3(){ C3 c3; return sum3(c3); }
class S4 { protected: int im4=1; int g4() { return 2; } }; class C4 : public S4 { public: friend struct F4; int ownr4(C4 &o4) { return o4.im4 + o4.g4(); } }; struct F4 { int f4(C4 &c4) { return c4.im4 + c4.g4(); } };
int go4(){ C4 c4; return F4().f4(c4) + c4.ownr4(c4); }
namespace r5 { struct X5 { int d5[3]; }; int*begin(X5 &x5){ return x5.d5; } int*end(X5 &x5){ return x5.d5 + 3; } }
int go5(){ int s5=2; r5::X5 x5{{1, 2, 3}}; for(int i5:x5) s5+=i5; return s5; }
namespace r6 { struct X6 { int d6[3]; }; struct It6 { int *p6; int &operator*() { return *p6; } It6 &operator++() { ++p6; return *this; } bool operator!=(const It6 &o6) const { return p6 != o6.p6; } }; It6 begin(X6 &x6){ return {x6.d6}; } It6 end(X6 &x6){ return {x6.d6 + 3}; } }
int go6(){ int begin=2, end = 1; r6::X6 x6{{1, 2, 3}}; for(int i6:x6) begin+=i6; return begin + end; }
namespace r7 { struct X7 { int n7; }; int*begin(X7){ return nullptr; } int*end(X7){ return nullptr; } }
int go7(){ int b7=2; for(auto i7:r7::X7{b7}) b7+=i7; return b7; }
namespace p8 { int f8(){ return 1; } namespace r8 { int g8(){ return p8::f8(); } struct p8 { static int f8(){ return 5; } }; int h8(){ return p8::f8(); } } }
int go8(){ return p8::r8::g8() * 10 + p8::r8::h8(); }
template<class T9,class U9> struct P9 { T9 a9; U9 b9; template<class V9> friend auto operator+(const P9&p9,const V9&v9)->P9<T9,V9> { return {p9.a9,v9}; } };
int go9(){ P9<int,char> p9{1,'c'}; auto q9=p9+2.5; return (int)q9.b9; }
template<class T10,class U10> struct P10 { T10 a10; U10 b10; template<class V10> friend P10<T10,V10> operator+(const P10&p10,const V10&v10) { return {p10.a10,v10}; } };
int go10(){ P10<int,char> p10{1,'c'}; auto q10=p10+2.5; return (int)q10.b10; }
template<class T11,class U11> struct P11 { T11 a11; U11 b11; template<class V11> friend P11<T11,V11> add11(const P11&p11,const V11&v11) { return {p11.a11,v11}; } };
int go11(){ P11<int,char> p11{1,'c'}; auto q11=add11(p11, 2.5); return (int)q11.b11; }
template<class T12,class U12> struct P12 { T12 a12; U12 b12; template<class V12> friend auto operator+(const P12&p12,const V12&v12)->P12<T12,V12> { return {p12.a12,v12}; } };
int go12(){ P12<int,char> p12{1,'c'}; auto q12=p12+2.5; return (int)q12.b12; }
struct Q13 { int a13; friend auto f13(const Q13 &q13) -> long { return q13.a13; } friend auto operator-(const Q13 &q13) -> Q13 { return {-q13.a13}; } friend auto g13(Q13 q13) { return q13.a13 * 1.5; } template <class V13> friend auto h13(const Q13 &q13, V13 v13) -> decltype(v13 + 1) { return q13.a13 + v13; } };
int go13(){ Q13 q13{4}; static_assert(__is_same(decltype(f13(q13)), long)); static_assert(__is_same(decltype(h13(q13, 'a')), int)); return f13(q13) + (-q13).a13 + (int)g13(q13) + h13(q13, 2); }
template<class T14> struct W14 { T14 a14; friend auto operator*(const W14 &x14, const W14 &y14) -> W14<decltype(x14.a14 * y14.a14)> { return {x14.a14 * y14.a14}; } template <class U14> auto to14() const -> W14<U14> { return {U14(a14)}; } };
int go14(){ W14<int> a14{3}, b14{4}; return (a14 * b14).a14 + a14.to14<char>().a14; }
int x15 = 1; namespace r15 { int g15() { return x15; } int x15 = 5; int h15() { return x15; } }
int go15(){ return r15::g15() * 10 + r15::h15(); }
struct p16 { static int f16() { return 1; } int v16 = 1; }; namespace r16 { int g16() { return p16::f16() + p16().v16; } struct p16 { static int f16() { return 5; } int v16 = 5; }; int h16() { return p16::f16() + p16().v16; } }
int go16(){ return r16::g16() * 10 + r16::h16(); }
int f17() { return 1; } namespace r17 { int g17() { return f17(); } int f17() { return 5; } int h17() { return f17(); } }
int go17(){ return r17::g17() * 10 + r17::h17(); }
namespace p18 { int f18() { return 1; } } namespace r18 { int g18() { return p18::f18(); } namespace p18 { int f18() { return 5; } } int h18() { return p18::f18(); } }
int go18(){ return r18::g18() * 10 + r18::h18(); }
typedef int T19; namespace r19 { int g19() { return sizeof(T19); } typedef char T19; int h19() { return sizeof(T19); } struct S19 { T19 t19; }; }
int go19(){ return r19::g19() * 10 + r19::h19() + sizeof(r19::S19); }
namespace p20 { int f20() { return 1; } struct S20 { int a20 = 1; }; } namespace r20 { int g20() { return p20::f20() + p20::S20().a20; } namespace p20 { int f20() { return 5; } struct S20 { int a20 = 5; }; } int h20() { return p20::f20() + p20::S20().a20; } namespace q20 { int k20() { return p20::f20(); } } int m20() { return ::p20::f20(); } }
int go20(){ return r20::g20() * 10 + r20::h20() + r20::q20::k20() + r20::m20(); }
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
