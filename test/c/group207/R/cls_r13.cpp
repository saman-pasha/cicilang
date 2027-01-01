#include <type_traits>
extern "C" int printf(const char *, ...);
struct A1 { int f1() { return 3; } int k1; static int s1; static int g1() { return 4; } }; int A1::s1 = 5; namespace n1 { int v1 = 6; int h1() { return 7; } }
int go1() { auto r1 = &(A1::s1); auto t2_1 = &(A1::g1); auto p1 = &(n1::v1); auto q1 = &(n1::h1); int (A1::*m1)() = &A1::f1; int *z1 = &(A1::s1); A1 a1; return *r1 + t2_1() + *p1 + q1() + (a1.*m1)() + *z1 + (n1::h1)() + (A1::g1)(); }
struct A2 { enum class E2 { a2, b2 = 5 }; enum class F2 : unsigned char { x2 = 200 }; static int k2(int) { return 1; } static int k2(E2) { return 2; } static int k2(...) { return 3; } E2 e2 = E2::b2; int m2() const { switch (e2) { case E2::a2: return 1; case E2::b2: return 7; } return 0; } };
int f2(int) { return 1; } int f2(...) { return 2; } template <class T2> int g2(T2 t2) { return static_cast<int>(t2); }
int go2() { A2 a2; return A2::k2(A2::E2::a2) + f2(A2::E2::b2) * 10 + g2(A2::E2::b2) + g2(A2::F2::x2) + a2.m2() + (a2.e2 == A2::E2::b2) + (a2.e2 > A2::E2::a2) + (int)a2.e2 + A2::k2(A2::F2::x2); }
struct A3 { enum class E3 : short { a3, b3 = 5 }; }; template <class T3> struct B3 { enum class G3 { p3 = 3, q3 }; T3 t3; G3 g3 = G3::q3; };
int go3() { B3<int> b3{1}; return std::is_convertible_v<A3::E3, int> + 2 * std::is_scoped_enum_v<A3::E3> + 4 * std::is_enum_v<A3::E3> + 8 * std::is_same_v<std::underlying_type_t<A3::E3>, short> + static_cast<int>(b3.g3) + 32 * std::is_convertible_v<B3<int>::G3, int>; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
}
