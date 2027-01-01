extern "C" int printf(const char *, ...);
struct A1 { virtual void f1() {} }; class B1 : A1 { void g1() { A1 *a1 = dynamic_cast<A1 *>(this); (void)a1; } }; class P1 : protected A1 { }; struct C1 : private A1 { };
int go1() { B1 b1; A1 *a1 = dynamic_cast<A1 *>(&b1); P1 p1; A1 *q1 = dynamic_cast<A1 *>(&p1); A1 &r1 = dynamic_cast<A1 &>(b1); C1 c1; C1 *d1 = dynamic_cast<C1 *>(a1); A1 *s1 = static_cast<A1 *>(&c1); A1 *t1 = &c1; return 0; }
struct S2 { int v2; int operator()() { return v2; } int operator()(int k2) const { return k2; } };
int go2() {
  S2 s2{1};
  const S2 &c2 = s2;
  c2(1);
  c2();
  const S2 d2 = s2;
  d2();
  return 0; }
int go3() {
  int x3 = 0;
  auto l3 = [x3]() mutable { x3 = 3; };
  const auto &c3 = l3;
  c3();
  const auto d3 = l3;
  d3();
  return 0;
}
int go4() {
  int x4 = 0;
  const auto g4 = [x4](auto) mutable { x4++; };
  g4(1);
  const auto h4 = [x4](int) mutable { x4++; };
  h4(1);
  h4();
  return 0;
}
template <class F5> void run5(const F5 &f5) { f5(); }
template <class F5> void run2_5(const F5 f5) { f5(1); }
int go5() {
  int x5 = 0;
  run5([x5]() mutable { x5 = 3; });
  run2_5([x5](int k5) mutable { x5 = k5; });
  run5([x5]() { return x5; });
  return 0;
}
template <int *P6> struct S6 { }; template <const int &R6> struct T6 { }; template <auto V6> struct U6 { };
template <int N6> struct I6 { };
int ga6[3]; static int gs6; struct Q6 { int v6; static int w6; } gq6;
void p6(int a6) {
  S6<&a6> q6;
}
int go6() {
  int k6;
  static int s6;
  S6<&k6> a6;
  S6<&s6> b6;
  S6<&gs6> c6;
  S6<ga6> d6;
  S6<nullptr> g6;
  S6<&Q6::w6> h6;
  T6<gs6> i6;
  T6<k6> j6;
  U6<&k6> l6;
  U6<&s6> m6;
  T6<s6> n6;
  I6<k6> o6;
  return 0;
}
template <template <class> class C7> struct S7 { };
template <class A7, class B7> struct P7 { };
template <class A7, class B7 = int> struct D7 { };
template <class... A7> struct V7 { };
template <int N7> struct I7 { };
template <class A7> using Al7 = D7<A7>;
template <template <class, class> class C7> struct S2_7 { };
template <class A7> struct One7 { };
template <template <class...> class C7> struct S3_7 { };
template <template <int> class C7> struct S4_7 { };
template <class T7, template <class> class C7> struct S5_7 { };
template <auto N7> struct Au7 { };
S7<P7> a7;
S7<D7> b7;
S7<V7> c7;
S7<Al7> e7;
S2_7<One7> f7;
S2_7<P7> g7;
S2_7<V7> h7;
S3_7<P7> k7;
S3_7<One7> l7;
S3_7<V7> m7;
S4_7<I7> n7;
S4_7<Au7> nn7;
S5_7<int, P7> o7;
S5_7<int, One7> p7;
template <template <class> class C8> struct S8 { };
template <int N8> struct I8 { };
template <template <int> class C8>
struct S4_8 { };
template <class A8> struct One8 { };
S8<I8> d8;
S4_8<One8> n8;
template <template <class> class C9> void f9() { }
template <class A9, class B9> struct P9 { };
template <class A9> struct One9 { };
template <template <class> class C9> using Al9 = C9<int>;
int go9() {
  f9<One9>();
  f9<P9>();
  Al9<One9> x9;
  Al9<P9> y9;
}
template <class T10> concept C10 = 1;
template <class T10> concept D10 = sizeof(T10) > 1;
template <class T10> concept E10 = T10::v10;
struct Q10 { static constexpr int v10 = 1; };
struct R10 { static constexpr bool v10 = true; };
template <class T10> concept F10 = D10<T10> && E10<T10>;
template <class T10> concept G10 = !1;
template <class T10> concept H10 = sizeof(T10);
constexpr int one10() { return 1; }
template <class T10> concept K10 = one10();
static_assert(E10<R10>);
static_assert(E10<Q10>);
static_assert(F10<Q10>);
static_assert(!G10<Q10>);
static_assert(H10<int>);
bool b10 = D10<int>;
template <E10 T10> void g10(T10) { }
int go10() { g10(R10{}); return b10; }
int main() { return 0; }
