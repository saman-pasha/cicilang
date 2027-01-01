extern "C" int printf(const char *, ...);
struct A1 { int a1 = 1; virtual int f1(double) { return 10; } int f1(int) { return 11; } virtual int f1(const char *) const { return 12; } virtual ~A1() {} };
struct B1 : A1 { using A1::f1; int f1(char *) { return 20; } };
int go1() { B1 b1; char q1[] = "x"; return b1.f1(2.5) + b1.f1(1) + b1.f1("x") + b1.f1(q1); }
struct A2 { int f2(int) { return 11; } int f2(double) { return 10; } };
struct B2 : A2 { using A2::f2; int f2(char *) { return 20; } }; struct C2 : B2 { using B2::f2; int f2(long *) { return 3; } };
int go2() { B2 b2; C2 c2; char q2[] = "x"; return b2.f2(2.5) + b2.f2(1) + b2.f2(q2) + c2.f2(1) + c2.f2(1.5); }
struct B3 { int f3(int) { return 11; } int f3(double) { return 10; } };
template <class T3> struct T1_3 : T3 { using T3::f3; int f3(T3 *) { return 40; } };
int go3() { T1_3<B3> t3; return t3.f3(1) + t3.f3(2.5) + t3.f3((B3 *) 0); }
struct AA4 { virtual int h4(int) { return 50; } virtual int h4(int) const { return 51; } int h4(int, int) { return 52; } virtual ~AA4() {} }; struct BB4 : AA4 { using AA4::h4; int h4(int) const override { return 61; } };
int go4() { BB4 bb4; const BB4 &cb4 = bb4; AA4 &ab4 = bb4; const AA4 &ac4 = bb4; return bb4.h4(1) + cb4.h4(1) + ab4.h4(1)+ ac4.h4(1)+ bb4.h4(1, 2)+ ab4.h4(1, 2); }
enum class N2_5 { a5, b5 }; namespace n2_5 { using N2_5 = double; N2_5 f5(N2_5 x5) { return x5 / 2; } namespace m2_5 { N2_5 z5 = 1.5; } } using namespace n2_5;
int go5() { ::N2_5 y5 = ::N2_5::b5; n2_5::N2_5 x5 = 4.5; return (int)y5 * 100 + (int)(x5 * 10) + (int)(f5(3) * 10) + (int)(n2_5::m2_5::z5 * 10); }
namespace a6 { int h6() { return 1; } int h6(char) { return 2; } int k6(char) { return 6; } } using namespace a6; int h6(int) { return 3; } using a6::k6; int k6(int) { return 7; }
int go6() { return ::h6('c') * 100 + h6('c') * 10 + h6() + ::k6('c') + ::k6(1); }
enum class C7 { R7, G7 }; struct L7 { using C7::G7; static int f7() { return (int)G7; } using enum C7; }; struct M7 { using enum C7; using C7::R7; }; template <class T7> struct N7 { using C7::R7; using enum C7; T7 t7 = (T7)G7; }; struct O7 { using C7::G7; struct I7 { using C7::G7; }; };
int go7(){ return (int)L7::G7 + (int)L7::R7 + L7::f7() + (int)L7().G7 + (int)M7::G7 + N7<int>().t7 + (int)O7::G7 + (int)O7::I7::G7; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
}
