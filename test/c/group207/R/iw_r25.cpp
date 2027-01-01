#include <concepts>
#include <memory>
#include <type_traits>
extern "C" int printf(const char *, ...);
struct B1 { int b1 = 1; }; struct P1 : private B1 { friend int peek1(P1 &p1); }; struct Q1 : protected B1 { }; struct R1 : P1 { };
static_assert(!std::is_convertible_v<P1 *, B1 *> && !std::is_convertible_v<P1 &, B1 &> && !std::is_convertible_v<Q1 *, B1 *> && !std::is_convertible_v<R1 *, B1 *> && std::is_base_of_v<B1, P1> && !std::is_convertible_v<P1, B1>);
int peek1(P1 &p1) { B1 &b1 = p1; return b1.b1; }
struct X1 : std::enable_shared_from_this<X1> { int k1 = 3; }; class Y1 : std::enable_shared_from_this<Y1> { public: int k1 = 4; bool live1() { try { return shared_from_this().get() == this; } catch (const std::bad_weak_ptr &) { return false; } } };
int go1() { P1 p1; auto x1 = std::make_shared<X1>(); auto y1 = std::make_shared<Y1>(); return peek1(p1) - 1 + (x1->shared_from_this()->k1 - 3) + (y1->live1() ? 5 : 0); }
struct A2 { int a2 = 1; }; struct B1_2 : A2 { }; struct B2_2 : A2 { }; struct D2 : B1_2, B2_2 { }; struct C1_2 : virtual A2 { }; struct C2_2 : virtual A2 { }; struct E2 : C1_2, C2_2 { };
static_assert(!std::is_convertible_v<D2 *, A2 *> && !std::is_convertible_v<D2 &, const A2 &> && !std::is_convertible_v<D2, A2> && std::is_convertible_v<E2 *, A2 *> && std::is_convertible_v<E2, A2> && std::is_base_of_v<A2, D2>);
int f2(A2 *) { return 1; } int f2(...) { return 2; } template <class T2> auto g2(T2 *p2) -> decltype(f2(p2), 1) { return 3; } int g2(void *) { return 4; }
template <class T2> concept Fs2 = requires(T2 *p2) { f2(p2); }; template <class T2> concept Ss2 = requires(T2 *p2) { static_cast<A2 *>(p2); }; template <class T2> concept Is2 = requires(T2 *p2) { { p2 } -> std::convertible_to<A2 *>; };
int go2() { D2 d2; E2 e2; return g2(&d2) - 4 + g2(&e2) - 3 + (Fs2<D2> ? 10 : 0) + (Ss2<D2> ? 20 : 0) + (Fs2<E2> ? 0 : 40) + (Ss2<E2> ? 0 : 80); }
struct B3 { int b3 = 1; B3() = default; }; struct P3 : private B3 { static bool in3() { return std::is_convertible_v<P3 *, B3 *>; } static constexpr bool rq3() { return requires(P3 *p3, void (*f3)(B3 *)) { f3(p3); }; } friend constexpr bool fr3() ; };
constexpr bool fr3() { return requires(P3 *p3, void (*f3)(B3 *)) { f3(p3); }; } template <class T3> concept Ob3 = requires(T3 *p3, void (*f3)(B3 *)) { f3(p3); }; template <class T3> concept Rf3 = requires(T3 &p3, void (*f3)(B3 &)) { f3(p3); }; template <class T3> concept Cr3 = requires(T3 &p3, void (*f3)(const B3 &)) { f3(p3); }; template <class T3> concept Vl3 = requires(T3 &p3, void (*f3)(B3)) { f3(p3); };
static_assert(!Ob3<P3> && !Rf3<P3> && !Cr3<P3> && P3::rq3() && fr3()); int go3() { return P3::in3() ? 1 : 0; }
struct A4 { int a4 = 1; }; struct T4 : A4 { T4() = default; operator A4 *() { return this; } }; struct D1_4 : A4 { }; struct D2_4 : A4 { }; struct D4 : D1_4, D2_4 { operator D1_4() const { return D1_4(); } };
struct W4 { int w4; W4(const A4 &a4) : w4(a4.a4) { } }; struct Z4 { int z4 = 0; template <class U4> Z4(const U4 &) : z4(9) { } Z4(const Z4 &) = default; }; struct Z1_4 : Z4 { Z1_4() : Z4(1) { } }; struct Z2_4 : Z4 { Z2_4() : Z4(1) { } }; struct ZZ4 : Z1_4, Z2_4 { };
static_assert(std::is_convertible_v<D4, D1_4> && !std::is_convertible_v<D4, A4> && !std::is_convertible_v<D4, W4> && std::is_convertible_v<D1_4, W4> && std::is_convertible_v<ZZ4, Z4> && std::is_constructible_v<Z4, ZZ4 &> && !std::is_constructible_v<A4 &, D4 &> && !std::is_constructible_v<A4, D4> && !std::is_assignable_v<A4 &, D4> && !std::is_assignable_v<A4 *&, D4 *> && std::is_assignable_v<A4 *&, D1_4 *>);
int go4() { ZZ4 z4; Z4 c4 = z4; return c4.z4 - 9; }
struct A5 { int a5 = 1; }; struct D1_5 : A5 { }; struct D2_5 : A5 { }; struct D5 : D1_5, D2_5 { }; void f5(const A5 &); void g5(A5); struct M5 { void h5(A5 *); M5(); M5(A5 &); }; template <class T5> concept F5 = requires(T5 &t5) { f5(t5); }; template <class T5> concept G5 = requires(T5 &t5) { g5(t5); }; template <class T5> concept H5 = requires(T5 &t5, M5 m5) { m5.h5(&t5); }; template <class T5> concept C5 = requires(T5 &t5) { M5(t5); }; template <class T5> concept I5 = requires(T5 &t5) { M5{t5}; };
static_assert(F5<D1_5> && !F5<D5> && G5<D1_5> && !G5<D5> && H5<D1_5> && !H5<D5> && C5<D1_5> && !C5<D5> && I5<D1_5> && !I5<D5>); template <class T5> auto ff5(T5 &t5, int) -> decltype(f5(t5), 1) { return 1; } template <class T5> int ff5(T5 &t5, ...) { return 2; }
int go5() { D1_5 x5; D5 y5; return ff5(x5, 1) * 10 + ff5(y5, 1) - 12; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
}
