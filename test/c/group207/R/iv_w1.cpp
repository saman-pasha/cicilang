extern "C" int printf(const char *, ...);
int f1() { decltype(auto) const x1 = 1; return x1; }
const decltype(auto) y1 = 1;
decltype(auto) volatile z1 = 1;
decltype(auto) ok1 = 1;
static decltype(auto) ok2_1 = 2;
decltype(auto) *pp1 = &ok1;
decltype(auto) &rr1 = ok1;
const auto c1 = 1;
int k2_1() { const decltype(auto) q1 = 1; return q1; }
decltype(auto) const ff1() { return 1; }
struct A2 { A2(int); explicit A2(char); explicit operator int() const; template <class T2> explicit A2(T2 *); };
explicit A2::A2(int) {}
explicit A2::operator int() const { return 1; }
explicit int x2;
explicit void f2();
template <class T2> explicit A2::A2(T2 *) {}
inline explicit A2::A2(char) {}
namespace n3 { int a3; }
struct S3 { using namespace n3; int v3; };
struct T3 { int w3; using namespace n3; using S2_3 = int; };
struct A4 { static int v4; int w4; static void f4(); typedef int T4; enum E4 { e1_4 }; };
using A4::v4;
using A4::w4;
using A4::f4;
using A4::T4;
using A4::e1_4;
int go4() { using A4::v4; using A4::T4; return 0; }
struct B4 : A4 { using A4::v4; };
struct S5 { void f5() override; virtual void g5() final; virtual void h5() override; };
struct T5 : S5 { void g5(); void f5() final; };
template <class T5> void o5() override; template <class T5> void o2_5() final {}
auto l5 = []() override { };
struct A6 { static int v6; int w6; static void f6(); typedef int T6; enum E6 { e1_6 }; enum class F6 { f1_6 }; static const int c6 = 1; static constexpr int d6 = 2; struct N6 { }; };
using A6::v6;
using A6::w6;
using A6::f6;
using A6::T6;
using A6::c6;
using A6::d6;
using A6::N6;
using A6::E6;
using A6::F6;
using A6::nope6;
struct A7 { static int v7; typedef int T7; enum E7 { e1_7 }; };
using A7::e1_7;
using A7::v7;
int go7() {
  using A7::T7;
  using A7::e1_7;
  return 0;
}
struct O8 { void m8() { struct L8 { template <class T8> void f8(T8) {} }; } };
template <class T8> void tf8(T8) { struct L8 { template <class U8> void f8(U8) {} }; }
auto l8 = [] { struct L8 { template <class U8> void f8(U8) {} friend void ff8() {} }; };
typedef int f9() { return 1; }
typedef void g9(int) { }
typedef int ok9();
int go9() { return 0; }
int main() { return 0; }
