// A template's own text has the access of its function and of the classes around it ([class.friend], [class.access.nest]):
// friend function templates, friend class templates, an operator's, a class template in a class, in a namespace too.
extern "C" int printf(const char *, ...);
namespace a2 {
class G { int g = 6; template <class T> friend class W; template <class T> friend int operator%(const G &, T); template <class T> friend class V; public: G() {} };
template <class T> class W { public: int get(const G &x) { return x.g; } int out(const G &x); template <class U> int m(U, const G &x) { return x.g + 1; } W() {} W(const G &x) { v = x.g; } int v = 0; };
template <class T> int W<T>::out(const G &x) { return x.g + 2; }
template <class T> int operator%(const G &x, T) { return x.g * 3; }
template <class T> class V { public: struct N { int n(const G &x) { return x.g; } }; };
int run() { G g; W<int> w(g); return w.get(g) + w.out(g) + w.m(1, g) + g % 1 + w.v + V<int>::N().n(g); }
}
namespace a3 {
class O { static int s; int k = 2; public:
  template <class T> struct N { int g() { return O::s; } int h(O &o) { return o.k; } static int q(O &o); };
  template <class T> static int f(O &o) { return o.k + s; }
};
int O::s = 4;
template <class T> int O::N<T>::q(O &o) { return o.k * 2; }
int run() { O o; O::N<int> n; return n.g() + n.h(o) + O::f<int>(o) + O::N<int>::q(o); }
}
namespace a4 {
template <class T> class W { T t; public: W(T x) : t(x) {} int of(W<int> &w) { return w.t; } };
template <class T> class B { protected: int p = 3; };
struct D : B<int> { template <class T> int f(T) { return p; } template <class T> int g(D &d, T) { return d.p; } };
int run() { W<int> a(3), b(4); D d; return a.of(b) + d.f(1) + d.g(d, 2); }
}
namespace a5 {
namespace n { class G { int g = 6; template <class T> friend int pk(const G &, T); template <class T> friend struct S; };
template <class T> int pk(const G &x, T) { return x.g; }
template <class T> struct S { static int a(const G &x) { return x.g; } }; }
int run() { n::G g; return pk(g, 1) + n::S<int>::a(g); }
}
namespace a6 {
class G { int g = 6; G() {} G(int x) : g(x) {} template <class T> friend G mk(T); template <class T> friend struct S; public: int v() { return g; } };
template <class T> G mk(T) { G a(3); return G(a.g + 1); }
template <class T> struct S { G m; S() : m(2) {} int f() { G q; return q.g + m.g; } };
int run() { S<int> s; return mk(1).v() + s.f(); }
}
int main() { printf("%d %d %d %d %d\n", a2::run(), a3::run(), a4::run(), a5::run(), a6::run()); return 0; }
