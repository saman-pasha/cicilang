extern "C" int printf(const char *, ...);
int g1(double){ return 1; }
template<class T1> int call1(T1 t1){ return g1(t1); }
int g1(int){ return 2; }
int go1(){ printf("%d %d\n", call1(1), g1(1)); return 0; }
int g2(double){ return 1; }
template<class T2> int nd2(T2){ return g2(3); }
int g2(int){ return 2; }
namespace m2 { struct X2{}; int g2(X2){ return 3; } }
int go2(){ printf("%d %d %d\n", nd2(0), g2(1), g2(m2::X2{})); return 0; }
struct A3 { int k3; }; int h3(const void *){ return 1; } int h3(...) { return 5; }
template<class T3> int call3(T3 t3){ return h3(t3); }
template<class T3> int call2_3(T3 t3){ T3 u3 = t3;
  return h3(u3); }
int h3(A3){ return 2; } int h3(int){ return 3; }
enum E3 { X3 }; int h3(E3){ return 4; }
int go3(){ printf("%d %d %d %d %d\n", call3(A3{1}), call2_3(A3{1}), call3(1), call2_3(2), call3(X3)); return 0; }
namespace n4 { int g4(double){ return 1; } template<class T4> int call4(T4 t4){ return g4(t4); } int g4(int){ return 2; } struct S4 { operator int() const { return 1; } }; int g4(S4){ return 7; } }
template <class T4> struct Q4 { int m4(T4 t4) { return n4::call4(t4); } };
int go4(){ printf("%d %d %d\n", n4::call4(1), n4::call4(n4::S4{}), Q4<n4::S4>().m4(n4::S4{})); return 0; }
namespace x5 { int f5(int){ return 1; } } namespace y5 { int f5(double){ return 2; } }
using namespace x5; using namespace y5;
int go5(){ printf("%d %d\n", f5(1), f5(1.5)); return 0; }
int f6(int){ return 1; } namespace a6 { int f6(double){ return 2; } }
int go6(){ { using namespace a6; printf("%d %d ", f6(1), f6(1.5)); } printf("%d %d\n", f6(1), f6(1.5)); return 0; }
namespace x7 { int f7(int){ return 1; } } namespace y7 { int f7(double){ return 2; } } namespace z7 { int f7(const char *){ return 3; } }
int go7(){ using namespace x7; using namespace y7; using namespace z7; printf("%d %d %d\n", f7(1), f7(1.5), f7("a")); int (*p7)(double) = f7; printf("%d\n", p7(1)); return 0; }
namespace x8 { int f8(int){ return 1; } } namespace y8 { int f8(double){ return 2; } }
namespace z8 { using namespace x8; using namespace y8; int g8(){ return f8(1) * 10 + f8(1.5); } }
int go8(){ printf("%d %d\n", z8::f8(1)*10+z8::f8(1.5), z8::g8()); return 0; }
namespace x9 { int f9(int){ return 1; } } namespace y9 { int f9(double){ return 2; } template <class T9> int f9(T9 *){ return 4; } }
using namespace x9;
int g9(){ return f9(1.5); }
using namespace y9;
int go9(){ int i9; printf("%d %d %d %d\n", g9(), f9(1), f9(1.5), f9(&i9)); { int f9 = 3; printf("%d\n", f9); } return 0; }
namespace x10 { int f10(int){ return 1; } namespace in10 { int f10(char){ return 5; } } } namespace y10 { int f10(double){ return 2; } }
namespace w10 { using namespace x10::in10; int f10(long){ return 7; } int t10(){ return f10('a') * 10 + f10(1L); } }
using namespace w10; int go10(){ using namespace y10; printf("%d %d %d\n", w10::t10(), f10(1.5), f10(1L)); return 0; }
namespace p11 { namespace q11 { int f11(){ return 1; } } int go11(){ return q11::f11(); } } namespace q11 { int f11(){ return 2; } }
int go11(){ return p11::go11(); }
namespace p12 { namespace q12 { int f12(){ return 1; } } } namespace q12 { int f12(){ return 2; } }
int go12(){ namespace q12=p12::q12; return q12::f12(); }
namespace d13 { int t13(){ return 1; } } namespace lib13 { namespace d13 { int t13(){ return 2; } } using d13::t13; }
int go13(){ return lib13::t13(); }
namespace a14 { namespace b14 { int f14() { return 1; } struct S14 { int k14 = 4; }; } } namespace c14 { namespace b14 { int f14() { return 2; } struct S14 { int k14 = 5; }; } } namespace b14 { int f14() { return 3; } struct S14 { int k14 = 6; }; }
namespace a14 { int g14() { return b14::f14() + b14::S14().k14; } } namespace c14 { int g14() { return b14::f14() + b14::S14().k14; } } int g14() { return b14::f14() + b14::S14().k14; } namespace z14 { using a14::b14::f14; using c14::b14::S14; int g14() { return f14() + S14().k14; } }
int go14() { printf("%d %d %d %d %d %d\n", a14::g14(), c14::g14(), g14(), a14::b14::f14() + c14::b14::f14(), z14::g14(), z14::f14() + z14::S14().k14); return 0; }
namespace w15 { int f15(char){ return 2; } int t15(){ int f15(long); return f15(1); } int f15(long){ return 5; } }
int go15(){ printf("%d %d\n", w15::t15(), w15::f15('a')); return 0; }
namespace s16 { int g16(){ return 1; } int t16(){ int g16(); return g16(); } struct M16 { int m16() { extern int g16(); return g16(); } }; } int g16(){ return 2; }
int go16(){ int g16(); printf("%d %d %d\n", s16::t16(), s16::M16().m16(), g16()); return 0; }
int f17(double){ return 1; } int go17(){ int f17(int); printf("%d %d\n", f17(1.5), ::f17(1.5)); { int f17(double); printf("%d\n", f17(1)); } return 0; } int f17(int){ return 2; }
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
