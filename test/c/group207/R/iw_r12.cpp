#include <string>
#include <utility>
#include <vector>
extern "C" int printf(const char *, ...);
extern "C" int puts(const char *);
namespace geo1 { class P1 { std::string n1; int a1; public: P1(std::string n1, int a1) : n1(std::move(n1)), a1(a1) {}
  template <std::size_t I1> decltype(auto) get() const& { if constexpr (I1 == 0) return (n1); else return a1; } }; }
namespace std { template <> struct tuple_size<geo1::P1> : integral_constant<size_t, 2> {}; template <> struct tuple_element<0, geo1::P1> { using type = string; }; template <> struct tuple_element<1, geo1::P1> { using type = int; }; }
int go1() { geo1::P1 p1("a", 2); const auto& [x1, y1] = p1; return y1 - 2; }
class P2 { std::string n2; int a2; public: P2(std::string n2, int a2) : n2(std::move(n2)), a2(a2) {} int g2() { return n2.size() + a2; } };
namespace std { template <> struct tuple_size<P2> : integral_constant<size_t, 2> {}; }
int go2() { P2 p2("a", 2); return p2.g2() - 3; }
namespace geo3 { class P3 { std::string n3; int a3; public: P3(std::string n3, int a3) : n3(std::move(n3)), a3(a3) {} int g3() { return n3.size() + a3; } }; }
int go3() { geo3::P3 p3("a", 2); return p3.g3() - 3; }
struct C4 { int d4; C4(int x4) : d4(x4) {} };
struct F4 { int d4; F4(const C4& c4) : d4(c4.d4) {} };
int f4(const std::vector<F4>& v4) { return v4[1].d4; }
int go4() { return f4({C4(1), C4(2)}) - 2; }
struct C5 { int d5; explicit C5(int x5) : d5(x5) {} };
struct F5 { int d5; F5(const C5& c5) : d5(c5.d5) {} };
int f5(const std::vector<F5>& v5) { return v5[1].d5; }
int go5() { return f5({C5(1), C5(2)}) - 2; }
struct F6 { int d6; F6(int c6) : d6(c6) {} };
int f6(const std::vector<F6>& v6) { return v6[1].d6; }
int go6() { return f6({F6(1), F6(2)}) - 2; }
struct F7 { int d7; F7(int c7, int e7) : d7(c7 + e7) { puts("two"); } F7(const F7 &o7) : d7(o7.d7) { puts("copy"); } ~F7() { puts("end"); } };
int f7(const std::vector<F7> &v7) { int s7 = 0; for (auto &x7 : v7) s7 += x7.d7; return s7; }
int go7() { int a7 = f7({F7(1, 2), F7(2, 3)}); printf("%d\n", a7); return 0; }
struct F8 { int d8; explicit F8(int c8) : d8(c8) {} };
int f8(const std::vector<F8> &v8) { int s8 = 0; for (auto &x8 : v8) s8 += x8.d8; return s8; }
struct G8 { std::vector<F8> v8; G8(std::vector<F8> w8) : v8(w8) {} };
int go8() { int a8 = f8({F8(1), F8(2)}); G8 g8({F8(3), F8(4)}); printf("%d %d\n", a8, f8(g8.v8)); return 0; }
template <class T9> struct P9 { T9 *p9; explicit operator bool() const { return p9; } T9 operator*() { return *p9; } }; int k9 = 3; P9<int> mk9() { return {&k9}; }
int go9() { if (P9<int> q9 = mk9()) { if (std::vector<int> *v9 = nullptr) return 1; return *q9 - 3; } return 2; }
template <class T10> struct Ser10;
template <class T10> struct Ser10<std::vector<T10>> { static int f10(const std::vector<T10>& v10) { int s10 = 0; for (std::size_t i10 = 0; i10 < v10.size(); ++i10) s10 += v10[i10]; return s10; } };
int go10() { printf("%d\n", Ser10<std::vector<int>>::f10({1, 2})); return 0; }
template <class T11> int f11(const std::vector<T11>& v11) { int s11 = 0; for (int x11 : v11) s11 += x11; return s11; }
int go11() { return f11<int>({1, 2}) - 3; }
template <class T12> struct A12 { static int f12(const std::vector<T12>& v12) { int s12 = 0; for (int x12 : v12) s12 += x12; return s12; } int g12(const std::vector<T12>& v12) { return f12(v12); } };
int go12() { A12<int> a12; return A12<int>::f12({1, 2}) - 3 + a12.g12({4, 5}) - 9; }
struct A13 { static int f13(const std::vector<int>& v13) { int s13 = 0; for (int x13 : v13) s13 += x13; return s13; } static int g13(std::vector<int> v13, int k13) { return f13(v13) + k13; } };
int go13() { return A13::f13({1, 2}) - 3 + A13::g13({4, 5}, 1) - 10; }
template <class T14> struct A14 { static int f14(const std::vector<T14>& v14) { return v14.size(); } };
int go14() { return A14<int>::f14({1, 2}) - 2; }
template <class T15> struct A15 { static int f15(const std::vector<T15>& v15) { return v15.size(); } };
int go15() { std::vector<int> v15{1, 2}; return A15<int>::f15(v15) - 2; }
template <class T16> struct A16 { int f16(const std::vector<T16>& v16) { return v16.size(); } };
int go16() { return A16<int>().f16({1, 2}) - 2; }
template <class T17> struct P17 { T17 v17; P17<std::vector<T17>> many17() const { return {{v17}}; } };
int go17() { P17<int> p17{3}; return p17.many17().v17.size() - 1; }
template <class T18> struct P18 { T18 v18; std::vector<P18> q18() const { return {*this}; } template <class U18> friend P18<std::pair<T18, U18>> operator&(P18 a18, P18<U18> b18) { return {{a18.v18, b18.v18}}; } };
int go18() { P18<int> p18{3}; return (p18 & p18).v18.second - 3 + p18.q18().size() - 1; }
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
}
