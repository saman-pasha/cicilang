// valid programs over the forms that a class, an instance and a member initializer are asked complete in (1.6.214)
struct S; struct S { struct Impl; Impl *p; S(); ~S(); int f(); static Impl gimp0; };
struct S::Impl { int x; S *back; };
S::S() : p(0) { }
S::~S() { }
int S::f() { return p ? p->x : 3 + sizeof(Impl); }
template<class T> struct Fwd; template<class T> struct User { Fwd<T> *p; Fwd<T> &r; static Fwd<T> *g(Fwd<T> *q) { return q; } };
template<class T> struct Fwd { T v; int k() { return v; } };
int u1(User<int> &u) { return u.p->v + u.r.k(); }
template<class T> struct Traits { typedef T type; enum { N = sizeof(T) }; static const int k = 3; };
template<class T> struct Holder { typename Traits<T>::type a; T b[Traits<T>::N]; int c[Traits<T>::k]; typedef typename Traits<T>::type *P; P q; T *f(T, T &, T *); const T d; static T s; };
template<> struct Traits<void> { typedef int type; enum { N = 2 }; static const int k = 1; };
template<class T> struct Hv { typename Traits<T>::type a; T *p; T f(); };
Hv<void> hv; Holder<int> *hp;
template<class T> struct Fn { T *fp; T &rf; }; int fnn(int a) { return a; }
int u2() { Fn<int(int)> z = { fnn, fnn }; return z.fp ? 0 : 1; }
template<class T> struct Crtp { int g() { return static_cast<T *>(this)->h(); } }; struct Dc : Crtp<Dc> { int h() { return 4; } };
template<class T> struct Bs : T { using T::T; int m; }; struct B0 { int z; B0() : z(1) { } }; Bs<B0> bs;
template<class T, class U = typename T::type> int sf(T *) { return 1; } template<class T> int sf(...) { return 2; }
struct NoT { }; int u3() { return sf<NoT>(0); }
template<class T> struct Fu { T f(T); void g(T, T *) const; }; Fu<int *> fu;
extern S *se; struct Op; struct Op { int o; }; Op *mk() { return 0; } int use(Op *o) { return o != mk() && !o; }
namespace n1 { struct A; struct A { int a; }; template<class T> struct W { T t; A x; }; W<A> w; }
struct M1 : n1::A { M1() : n1::A(), y(2) { } int y; }; struct M2 : M1 { typedef M1 base; M2() : base(), z(1) { } int z; };
template<class T> struct M3 : Bs<T> { M3() : Bs<T>(), k(1) { } int k; }; M3<B0> m3;
template<class T> struct M4 : T { M4() : T(), k(1) { } int k; }; M4<B0> m4;
int main() { S s; Dc d; M1 m; M2 m2; return s.f() - 3 - (int) sizeof(S::Impl) + d.g() - 4 + u3() - 2 + u2() + m.y - 2 + m2.z - 1 + bs.z - 1 + n1::w.x.a + m3.k - 1 + m4.z - 1; }
