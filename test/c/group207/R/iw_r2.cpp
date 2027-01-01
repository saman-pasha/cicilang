#include <type_traits>
#include <cstdio>
namespace n1 {
struct A { enum class E { x }; enum F { y }; struct In { enum G { q }; static int v; struct Deep { static int w; typedef long L; }; }; typedef In TI; static int s; int m; static int f(); template <class T> struct TM { static const int k = 3; }; }; struct D : A { using A::In; int g() { return (int)A::E::x + A::F::y + In::v + A::In::Deep::w + D::A::In::v + TI::v + A::TM<int>::k; } }; int A::In::v = 1; int A::In::Deep::w = 2;
namespace n { struct S { struct T { static int z; }; }; int S::T::z = 4; typedef S US; namespace k { using n::S; struct W : S { }; } } using namespace n; namespace al = n::k;
template <class T> struct P { typedef T V; struct I { static const int c = sizeof(T); }; int h() { return P::I::c + P<T>::I::c + T::In::v; } };
int go() { A::In::Deep::L l = 1; A a; a.A::m = 2; D d; d.A::m = 3; d.D::m++; int A::*pm = &A::m; return A::In::G::q + S::T::z + US::T::z + n::k::S::T::z + al::W::T::z + n::k::W::S::T::z + P<A>().h() + d.g() + l + a.*pm - 12 - 16 - 2 * sizeof(A) - 10; }
}
namespace n2 {
struct Any { template <class T> constexpr operator T() const; }; struct A0 { }; struct A1 { int a; }; struct A2 { const char *s; A0 z; }; struct A3 { A1 a; int b; double c; };
template <class T, int... I> struct Seq { }; template <class T, class... As> concept init = requires { T{As{}...}; };
template <class T> constexpr int count() { if constexpr (init<T, Any, Any, Any, Any>) return 4; else if constexpr (init<T, Any, Any, Any>) return 3; else if constexpr (init<T, Any, Any>) return 2; else if constexpr (init<T, Any>) return 1; else return 0; }
template <class T, class... As> constexpr int cnt() { if constexpr (requires { T{As{}..., Any{}}; }) return cnt<T, As..., Any>(); else return sizeof...(As); }
struct N0 { }; struct D { double d; float f; char c; bool b; long l; }; struct S2 { A3 x; A2 y; };
int go() { printf("%d %d %d %d %d\n", count<A0>(), count<A1>(), count<A2>(), count<A3>(), count<N0>()); printf("%d %d %d %d %d %d\n", cnt<A0>(), cnt<A1>(), cnt<A2>(), cnt<A3>(), cnt<D>(), cnt<S2>()); return 0; }
}
namespace n3 {
struct Any { int i; template <class T> operator T() const; };
template <class T, class = void> struct has1 { static const bool v = false; }; template <class T> struct has1<T, decltype(void(T{Any{0}}))> { static const bool v = true; };
template <class T, class = void> struct has2 { static const bool v = false; }; template <class T> struct has2<T, decltype(void(T{Any{0}, Any{1}}))> { static const bool v = true; };
struct P1 { int a; }; struct P2 { int a; double b; }; int go() { printf("%d %d %d %d\n", has1<P1>::v, has2<P1>::v, has1<P2>::v, has2<P2>::v); return 0; }
}
namespace n4 {
struct In { int a, b; }; struct W { int k; W(int x) : k(x) { } }; struct O { In i; int c; W w; }; struct Cv { operator In() const { return {7, 8}; } }; struct Dv : In { }; struct Ar { int q[2]; In r[2]; int z; };
struct OB : In { int m; };
int go() { In i{1, 2}; O o1{i, 3, 4}; O o2{1, 2, 3, 4}; O o3{Cv{}, 5, W(6)}; O o4{{1, 2}, 3, W{4}}; Dv d; d.a = 9; d.b = 10; O o5{d, 1, 2}; Ar a{1, 2, i, 3, 4, 5}; Ar a2{{1}, {i, Cv{}}, 6}; OB ob{i, 3}; OB ob2{1, 2, 3}; OB ob3{{4, 5}, 6};
  printf("%d %d %d %d %d %d\n", o1.i.b, o2.i.b + o2.c * 10 + o2.w.k * 100, o3.i.a + o3.c * 10 + o3.w.k * 100, o4.w.k, o5.i.a + o5.w.k, a.r[0].b + a.r[1].b * 10 + a.z * 100); printf("%d %d %d %d\n", a2.r[1].a, ob.a + ob.m * 10, ob2.b + ob2.m * 10, ob3.b + ob3.m * 10); return 0; }
}
namespace n5 {
struct E { }; struct D : E { }; int go() { D d; E e{d}; return 0; }
}
namespace n6 {
struct E { }; struct D : E { }; int go() { D d; E f = E{d}; return 0; }
}
namespace n7 {
struct E { }; struct D : E { }; int go() { D d; E e; const E g{e}; E h{g}; E i{E{}}; return 0; }
}
namespace n8 {
struct E { int k; }; struct D : E { }; int go() { D d; d.k = 5; E e{d}; E f = E{d}; E g = {d}; return e.k + f.k + g.k - 15; }
}
namespace n9 {
struct E { }; struct D : E { int z; }; int n = 0; D mk() { n++; return D(); } int k(E) { return 1; } int go() { E a = E{mk()}; return n - 1; }
}
namespace n10 {
struct E { }; struct D : E { int z; }; int n = 0; D mk() { n++; return D(); } int k(E) { return 1; } int go() { E b = mk(); return n - 1; }
}
namespace n11 {
struct E { }; struct D : E { int z; }; int n = 0; D mk() { n++; return D(); } int k(E) { return 1; } int go() { E c{mk()}; return n - 1; }
}
namespace n12 {
struct E { }; struct D : E { int z; }; int n = 0; D mk() { n++; return D(); } int k(E) { return 1; } int go() { k(mk()); return n - 1; }
}
namespace n13 {
struct E { }; struct D : E { int z; }; int n = 0; D mk() { n++; return D(); } int k(E) { return 1; } int go() { k(E(mk())); return n - 1; }
}
namespace n14 {
struct E { }; struct D : E { int z; }; int n = 0; D mk() { n++; return D(); } int k(E) { return 1; } int go() { E a = E(mk()); return n - 1; }
}
namespace n15 {
struct E { }; struct D : E { int z; }; int n = 0; D mk() { n++; return D(); } int k(E) { return 1; } E r() { return mk(); } int go() { r(); return n - 1; }
}
namespace n16 {
static_assert(std::integral_constant<int, 5>::value == 5 && std::integral_constant<bool, true>::value); enum class E { a }; static_assert(std::integral_constant<E, E::a>::value == E::a); template <class T, T... I> struct S { static constexpr int n = sizeof...(I); }; static_assert(S<char, 'a', 'b'>::n == 2 && S<int>::n == 0 && S<unsigned, 1, 2u, 3>::n == 3);
int go() { return 0; }
}
namespace n17 {
template <class T, T V> struct A { static constexpr T v = V; }; struct L { int z; constexpr bool operator==(const L &) const = default; };
int go() { A<L, L{3}> x; return x.v.z - 3; }
}
namespace n18 {
struct L { int z; }; struct B { static constexpr L v = L{3}; static constexpr L w = {4}; static constexpr int a[2] = {1, 2}; };
int go() { B x; B *p = &x; return x.v.z - 3 + p->w.z - 4 + x.a[1] - 2; }
}
namespace n19 {
struct L { int z; }; template <class T> struct B { static constexpr L v = L{sizeof(T)}; };
int go() { B<int> x; return x.v.z - 4 + B<char>::v.z - 1; }
}
namespace n20 {
template <class T, T V> struct A { static constexpr T v = V; };  struct L { int z; };
int go() { return A<L, L{3}>::v.z - 3; }
}
namespace n21 {
struct L { int z; }; struct B { static constexpr L v = L{3}; }; int go() { return B::v.z - 3; }
}
namespace n22 {
struct L { int z; }; struct B { static constexpr L w = {4}; }; int go() { return B::w.z - 4; }
}
namespace n23 {
struct L { int z; }; struct B { static constexpr L w{4}; }; int go() { const L *p = &B::w; return p->z - 4; }
}
namespace n24 {
struct L { int z; }; struct B { static constexpr L v = L{3}; }; int go() { B x; return x.v.z - 3; }
}
namespace n25 {
struct L { int z; }; struct B { static constexpr L w = {4}; }; int go() { B x; return x.w.z - 4; }
}
namespace n26 {
struct L { int z; }; struct B { static constexpr L v = L{3}; }; int go() { const L *p = &B::v; return p->z - 3; }
}
namespace n27 {
struct L { int z; }; struct B { static inline const L v = L{3}; static const L u; }; const L B::u = L{5}; int go() { return B::v.z - 3 + B::u.z - 5; }
}
namespace n28 {
struct L { int z; constexpr L(int a) : z(a) { } }; struct B { static constexpr L v = L{3}; static constexpr L w = L(4); static constexpr L u{5}; }; int go() { B b; return B::v.z - 3 + b.w.z - 4 + b.u.z - 5; }
}
namespace n29 {
struct L { int z; constexpr int get() const { return z; } }; constexpr L g{3}; struct O { static constexpr L a[2] = {{1}, {2}}; static constexpr L in{7}; }; struct B { static constexpr L v = g; static constexpr L w = O::a[1]; static constexpr L x = O::in; static constexpr L y = v; static const L z; }; const L B::z = g;
int go() { B b; const L *p = &B::w; return B::v.get() - 3 + p->get() - 2 + b.x.z - 7 + B::y.get() - 3 + B::z.z - 3; }
}
namespace n30 {
struct L { int z; }; L mk(int a) { return {a}; } int two() { return 2; } struct B { static inline L v = mk(3); static inline L w = L{two()}; static inline L x = L{two() + 1}; static L y; static inline const L q = L{two()}; static L r; }; L B::y = L{two()}; L B::r = mk(9);
int go() { B b; return B::v.z - 3 + b.w.z - 2 + B::x.z - 3 + B::y.z - 2 + B::q.z - 2 + B::r.z - 9; }
}
namespace n31 {
struct L { int z; ~L() { printf("~%d ", z); } }; struct B { static inline L v = L{3}; static L y; }; L B::y = L{5}; template <class T> struct C { static inline L c = L{sizeof(T)}; static const L d; }; template <class T> const L C<T>::d = L{sizeof(T) + 1};
int go() { printf("%d %d %d %d\n", B::v.z, B::y.z, C<int>::c.z, C<char>::d.z); return 0; }
}
namespace n32 {
struct P { double x, y; }; struct Color { unsigned char r, g, b; static constexpr Color red() { return Color{255, 0, 0}; } }; struct Cfg { static constexpr P origin = P{0.5, 1}; static constexpr Color bg = Color::red(); static constexpr P pts[] = {P{1, 2}, P{3, 4}}; static constexpr struct In { int k; } in = {5}; static constexpr P d = P{.x = 1, .y = 2}; };
int go() { return (Cfg::origin.x == 0.5 && Cfg::bg.r == 255 && Cfg::pts[1].y == 4 && Cfg::in.k == 5 && Cfg::d.y == 2) ? 0 : 1; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
  printf(" = %d\n", n13::go());
  printf(" = %d\n", n14::go());
  printf(" = %d\n", n15::go());
  printf(" = %d\n", n16::go());
  printf(" = %d\n", n17::go());
  printf(" = %d\n", n18::go());
  printf(" = %d\n", n19::go());
  printf(" = %d\n", n20::go());
  printf(" = %d\n", n21::go());
  printf(" = %d\n", n22::go());
  printf(" = %d\n", n23::go());
  printf(" = %d\n", n24::go());
  printf(" = %d\n", n25::go());
  printf(" = %d\n", n26::go());
  printf(" = %d\n", n27::go());
  printf(" = %d\n", n28::go());
  printf(" = %d\n", n29::go());
  printf(" = %d\n", n30::go());
  printf(" = %d\n", n31::go());
  printf(" = %d\n", n32::go());
}
