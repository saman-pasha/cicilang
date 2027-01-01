#include <cstdio>
namespace n1 {
namespace a{ inline namespace v1{ namespace fs{ inline int f(){return 0;} } } }
namespace fs=a::fs;
int go(){ return fs::f(); }
}
namespace n2 {
namespace a{ inline namespace v1{ namespace fs{ inline int f(){return 0;} struct S { int k; }; } } }
namespace gs=a::fs;
int go(){ gs::S s{0}; return gs::f() + s.k; }
}
namespace n3 {
namespace a{ inline namespace v1{ namespace fs{ inline int f(){return 0;} struct S { int k; }; } } }
int go(){ namespace q = a::fs; q::S s{0}; return q::f() + s.k; }
}
namespace n4 {
namespace a{ inline namespace v1{ inline namespace v2 { namespace fs{ inline int f(){return 0;} struct S { int k; }; } } } }
namespace b { namespace q = a::fs; int g() { q::S s{0}; return q::f() + s.k; } } int go(){ return b::g() + b::q::f(); }
}
namespace n5 {
namespace a{ inline namespace v1{ namespace fs{ inline int f(){return 0;} } } } namespace fs { int f() { return 1; } }
int go(){ return fs::f() + a::fs::f() - 1; }
}
namespace n6 {
namespace a{ inline namespace v1{ int x = 0; } } namespace b = a; int go(){ return b::x + b::v1::x + a::x; }
}
namespace n7 {
namespace a { namespace fs { int f() { return 4; } } } int g() { namespace fs = a::fs; return fs::f(); } namespace b { namespace fs = a::fs; int h() { return fs::f(); } } int go() { return g() + b::h() + b::fs::f(); }
}
namespace n8 {
template<long N> struct R{ static constexpr long num=N>1?N/2:N; typedef R<num> type; };
int go(){ R<2>::type r; return r.num-1; }
}
namespace n9 {
template<long N> struct R{ static constexpr long num=N>1?N/2:N; using type = R<num>; typedef R<num + 1> up; static const int k = 3; R<k> *p; };
int go(){ R<4>::type r; R<4>::up u; static_assert(__is_same(R<4>::up, R<3>)); R<1> o; static_assert(__is_same(decltype(o.p), R<3> *)); return r.num + u.num - 2; }
}
namespace n10 {
template<long N, long D> struct Q { static constexpr long g = N % 2 == 0 && D % 2 == 0 ? 2 : 1; static constexpr long num = N / g, den = D / g; typedef Q<num, den> type; }; template <long N, long D> int pr(Q<N, D>) { return N * 10 + D; }
int go(){ return pr(Q<6, 8>::type{}) + pr(Q<1, 2>::type{}) + pr(Q<3, 5>{}); }
}
namespace n11 {
template<int N> struct F { enum { val = N * 2 }; typedef F<val> next; int a[val]; }; int go() { F<2>::next n; return sizeof(n.a) / sizeof(int) - 8; }
}
namespace n12 {
template<class T, int N> struct A { static const int size = N; typedef A<T, size> self; T v[size]; self *me() { return this; } }; int go() { A<char, 3> a; a.v[1] = 3; return a.me()->v[1] + sizeof(A<char, 3>::self) - 6; }
}
namespace n13 {
template<long N> struct S { long a = N; }; template<long N> struct R{ static constexpr long num=N; typedef S<num> type; }; int go(){ R<2>::type r; return r.a-1; }
}
namespace n14 {
template<long N> struct S { long a = N; }; template<long N> struct R{ static constexpr long num=N; using type = S<num>; }; int go(){ R<2>::type r; return r.a-1; }
}
namespace n15 {
template<long N> struct S { long a = N; }; template<long N> struct R{ static constexpr long num=N; S<num> m; }; int go(){ R<2> r; return r.m.a-1; }
}
namespace n16 {
template<long N> struct S { long a = N; }; struct R{ static constexpr long num=2; typedef S<num> type; }; int go(){ R::type r; return r.a-1; }
}
namespace n17 {
template<long N> struct S { long a = N; }; template<long N> struct R{ static constexpr long num=N; typedef S<num> type; }; int go(){ R<2> q; R<2>::type r; return r.a-1; }
}
namespace n18 {
template<long N> struct S { long a = N; }; template<long N> struct R{ static constexpr long num=N; typedef S<num> type; }; int go(){ typename R<2>::type r; return r.a-1; }
}
namespace n19 {
template<long N, long D> struct Q { static constexpr long num = N / 2, den = D / 2; typedef Q<num, den> type; }; int go(){ Q<6, 8>::type q; return q.num; }
}
namespace n20 {
template<long N, long D> struct Q { static constexpr long num = N / 2; static constexpr long den = D / 2; typedef Q<num, den> type; }; int go(){ Q<6, 8>::type q; return q.num; }
}
namespace n21 {
template<long N> struct Q { static constexpr long num = N / 2; typedef Q<num> type; }; template <long N> int pr(Q<N>) { return N; } int go(){ return pr(Q<6>::type{}); }
}
namespace n22 {
template<long N> struct Q { static constexpr long num = N; typedef Q<num> type; }; template <long N> int pr(Q<N>) { return N; } int go(){ return pr(Q<6>::type{}) + pr(Q<3>{}); }
}
namespace n23 {
template <class T> class Holder { T v; public: Holder(T x) : v(x) {} T get() const { return v; } template <class U> friend class Holder; template <class U> T from(const Holder<U> &h) { return (T)h.v; } };
int go() { Holder<int> a(3); Holder<double> b(2.5); return a.from(b) + b.from(a) - 5; }
}
namespace n24 {
template <class T> struct P { template <class U> struct friend_of; template <class> friend class Q; private: T v = 1; }; template <class T> class Q { public: int g(P<T> &p) { return p.v; } int h(P<char> &p) { return p.v; } }; int go() { P<int> p; P<char> c; Q<int> q; return q.g(p) + q.h(c) - 2; }
}
namespace n25 {
namespace n { template <class T> class Ptr { T *p; template <class> friend class Ptr; public: Ptr(T *q = nullptr) : p(q) { } template <class U> Ptr(const Ptr<U> &o) : p(o.p) { } template <class U> bool same(const Ptr<U> &o) const { return p == o.p; } T *get() const { return p; } }; } struct B { int k = 4; }; struct D : B { }; int go() { D d; n::Ptr<D> a(&d); n::Ptr<B> b(a); return b.get()->k + b.same(a) - 5; }
}
namespace n26 {
struct I { virtual int f() { return 1; } virtual int k() { return 2; } virtual ~I() { } int i = 5; };
struct X1 : virtual I { int a = 3; int f() override { return 30 + a + i; } };
struct X2 : virtual I { int b = 4; virtual int m() { return 40 + b; } int k() override { return 400 + b; } };
struct X3 : virtual I { int c3 = 9; virtual int n() { return f() + k(); } };
struct Z : X1, X2 { int c = 5; }; struct Y : X2, X1 { int c = 6; }; struct W : X3, X2, X1 { }; struct V : Z, X3 { int m() override { return 7 + c3; } };
struct P { virtual int p() { return 11; } int pv = 1; }; struct Q : P, Z { int p() override { return 12 + b; } }; struct R : Y, P { int f() override { return 99; } };
template <class T> void all(T &t) { I *i = &t; X1 *x1 = &t; X2 *x2 = &t; printf("%d %d %d %d %d %d %d | ", i->f(), i->k(), x1->f(), x1->k(), x2->f(), x2->k(), x2->m()); }
int go() { Z z; Y y; W w; V v; Q q; R r; all(z); all(y); all(w); all(v); all(q); all(r); X3 *w3 = &w, *v3 = &v; printf("%d %d %d %d ", w3->f(), w3->k(), w3->n(), v3->n()); P *qp = &q, *rp = &r; printf("%d %d\n", qp->p(), rp->p()); return 0; }
}
namespace n27 {
struct I { virtual int f() { return 1; } virtual int k() { return 2; } virtual ~I() { } };
struct X1 : virtual I { int a = 3; int f() override { return 30 + a; } };
struct X2 : virtual I { int b = 4; virtual int m() { return 40 + b; } int k() override { return 400 + b; } };
struct X3 : virtual I { int c3 = 9; virtual int n() { return f() + k(); } };
struct Z : X1, X2 { int c = 5; }; struct Y : X2, X1 { int c = 6; }; struct W : X3, X2, X1 { }; struct V : Z, X3 { int m() override { return 7 + c3; } };
struct P { virtual int p() { return 11; } int pv = 1; }; struct Q : P, Z { int p() override { return 12 + b; } }; struct R : Y, P { int f() override { return 99; } };
template <class T> void all(T &t) { I *i = &t; X1 *x1 = &t; X2 *x2 = &t; printf("%d %d %d %d %d %d %d | ", i->f(), i->k(), x1->f(), x1->k(), x2->f(), x2->k(), x2->m()); }
int go() { Z z; Y y; W w; V v; Q q; R r; all(z); all(y); all(w); all(v); all(q); all(r); X3 *w3 = &w, *v3 = &v; printf("%d %d %d %d ", w3->f(), w3->k(), w3->n(), v3->n()); P *qp = &q, *rp = &r; printf("%d %d\n", qp->p(), rp->p()); return 0; }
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
}
