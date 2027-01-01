#include <cstddef>
#include <functional>
#include <type_traits>
#include <vector>
extern "C" int printf(const char *, ...);
extern "C" int puts(const char *);
template <class T1> struct P1 { std::function<T1(int)> run1; P1 many1() const { return {[r1 = run1](int s1) { return r1(s1) + 1; }}; } };
int go1() { P1<int> p1{[](int x1) { return x1 - 1; }}; return p1.many1().run1(5) - 5; }
struct P2 { std::function<int(int)> run2; P2 many2() const { return {[r2 = run2](int s2) { return r2(s2) + 1; }}; } P2 m2_2() const { return P2{[r2 = run2](int s2) { return r2(s2) + 1; }}; } P2 m3_2() const { auto q2 = run2; return {[q2](int s2) { return q2(s2) + 1; }}; } };
int go2() { P2 p2{[](int x2) { return x2 - 1; }}; return p2.many2().run2(5) - 5 + p2.m2_2().run2(5) - 5 + p2.m3_2().run2(5) - 5; }
template <class T3> struct P3 { std::function<T3(int)> run3; P3<std::vector<T3>> many3() const { return {[r3 = run3](int s3) { return std::vector<T3>(s3, r3(s3)); }}; } };
int go3() { P3<int> p3{[](int x3) { return x3 - 1; }}; return p3.many3().run3(5)[0] - 4; }
struct P4 { std::function<std::vector<int>(int)> run4; P4 many4() const { return {[r4 = run4](int s4) { return std::vector<int>(s4, r4(s4).size()); }}; } };
int go4() { P4 p4{[](int x4) { return std::vector<int>(x4); }}; return p4.many4().run4(5)[0] - 5; }
struct P5 { std::function<std::vector<int>(int)> run5; }; P5 many5(std::function<int(int)> run5) { return {[r5 = run5](int s5) { return std::vector<int>(s5, r5(s5)); }}; }
int go5() { return many5([](int x5) { return x5; }).run5(3)[0] - 3; return 0; }
struct P6 { std::function<std::vector<int>(int)> run6; }; P6 many6(int (*run6)(int)) { return {[r6 = run6](int s6) { return std::vector<int>(s6, r6(s6)); }}; }
int go6() { return many6([](int x6) { return x6; }).run6(3)[0] - 3; return 0; }
struct P7 { std::function<std::vector<int>(int)> run7; }; P7 many7(std::vector<int> run7) { return {[r7 = run7](int s7) { return std::vector<int>(s7, r7.size()); }}; }
int go7() { return many7({1, 2, 3}).run7(3)[0] - 3; }
struct P8 { std::function<std::vector<int>(int)> run8; }; P8 many8(std::function<int(int)> run8) { return P8{[r8 = run8](int s8) { return std::vector<int>(s8, r8(s8)); }}; }
int go8() { return many8([](int x8) { return x8; }).run8(3)[0] - 3; return 0; }
struct A9 { int v9; };
int go9() { std::function<int(A9 *, int)> fn9 = [](A9 *a9, int k9) { return a9 == NULL ? k9 : 0; }; return fn9(NULL, 9) - 9; }
struct A10 { int v10; };
int go10() { std::function<int(A10 *, int)> fn10 = [](A10 *a10, int k10) { return a10 == nullptr ? k10 : 0; }; return fn10(nullptr, 9) - 9; }
struct A11 { int v11; };
int go11() { std::function<int(A11 *, int)> fn11 = [](A11 *a11, int k11) { return k11; }; return fn11(0, 9) - 9; }
struct A12 { int v12; };
int go12() { std::function<int(A12 *)> fn12 = [](A12 *a12) { return a12 ? 1 : 0; }; A12 x12; return fn12(NULL) + fn12(&x12) - 1; }
struct Ctx13 { int &a13; const int &b13; int run13() const { return a13 + b13; } }; template <class F13> int with13(int x13, F13 f13) { int y13 = 2; return f13(Ctx13{x13, y13}); }
int go13() { printf("%d\n", with13(3, [](const Ctx13 &c13) { return c13.run13(); })); int a13 = 1, b13 = 2; Ctx13 c13{a13, b13}; a13 = 5; printf("%d\n", c13.run13()); Ctx13 *p13 = new Ctx13{a13, b13}; printf("%d\n", p13->run13()); delete p13; return 0; }
struct C14 { int k14; }; struct F14 { int operator()(const C14&) const { return 1; } template <class T14> int operator()(T14&&) const { return 2; } };
int go14() { C14 s14{1}; const C14 c14{2}; printf("%d%d%d\n", std::invoke(F14{}, C14{}), std::invoke(F14{}, s14), std::invoke(F14{}, c14)); return 0; }
struct C15 { int k15; }; struct F15 { int operator()(C15&&) const { return 1; } int operator()(const C15 &) const { return 2; } template <class T15> int operator()(T15&) const { return 3; } };
int go15() { C15 s15{1}; const C15 c15{2}; printf("%d%d%d\n", std::invoke(F15{}, C15{}), std::invoke(F15{}, s15), std::invoke(F15{}, c15)); return 0; }
struct P16 { void f16() {} int g16(int) const { return 1; } int v16(int, ...) { return 2; } int d16; int operator()(const char *) { return 3; } int operator()(int, int) const { return 4; } }; struct Q16 : P16 { }; struct R16 { operator P16 &(); };
template <class F16, class... A16> void t16(const char *n16) { printf("%s%d%d ", n16, std::is_invocable_v<F16, A16...>, std::is_nothrow_invocable_v<F16, A16...>); }
int go16() { t16<void (P16::*)(), int>("a"); t16<void (P16::*)(), P16 &, int>("b"); t16<void (P16::*)(), P16 &>("c"); t16<void (P16::*)(), Q16 *>("d"); t16<void (P16::*)(), const P16 &>("e"); t16<int (P16::*)(int) const, const P16 &, int>("f"); t16<int (P16::*)(int) const, P16, short>("g"); t16<int (P16::*)(int) const, P16 *, int *>("h"); t16<int (P16::*)(int) const, P16 *>("i");
  t16<int (P16::*)(int, ...), P16 &, int>("j"); t16<int (P16::*)(int, ...), P16 &, int, int, P16>("k"); t16<int (P16::*)(int, ...), P16 &>("l"); t16<int P16::*, P16 &>("m"); t16<int P16::*, P16 &, int>("n"); t16<int P16::*, R16>("o"); t16<void (P16::*)() const noexcept, P16>("p");
  t16<int (*)(int), const char *>("q"); t16<int (*)(int), int>("r"); t16<int (*)(int), int, int>("s"); t16<int (*)(int)>("t"); t16<int (&)(long), char>("u"); t16<P16, const char *>("v"); t16<const P16, const char *>("w"); t16<const P16 &, int, int>("x"); t16<P16, int>("y"); t16<int, int>("z"); t16<void (P16::*)(), std::reference_wrapper<P16>>("A"); t16<void (P16::*)(), std::reference_wrapper<P16>, int>("B"); puts(""); return 0; }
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
