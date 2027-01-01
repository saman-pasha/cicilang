// A FRIEND NAMES ITS OWN NAMESPACE'S FUNCTION AND CLASS ([namespace.memdef]/3) where another namespace has the names too.
extern "C" int printf(const char *, ...);
namespace p1 {
struct F; class G { int g = 5; G(int x) : g(x) {} template <class T> friend G mk(T); template <class T> friend struct S; friend struct F; template <class T> friend int pk(const G &, T); friend int pn(const G &); friend int operator+(const G &a, int k); };
struct F { static int f() { G x(2); return x.g; } };
template <class T> struct S { G m; S() : m(3) {} int f() { return m.g; } };
template <class T> G mk(T x) { return G(x); }
template <class T> int pk(const G &x, T) { return x.g; }
int pn(const G &x) { return x.g; }
int operator+(const G &a, int k) { return a.g + k; }
int run() { G a = mk(4); S<int> s; return F::f() * 1000 + s.f() * 100 + pk(a, 1) * 10 + pn(a) + (a + 1) * 10000; }
}
namespace p2 {
struct F; class G { int g = 6; G(int x) : g(x) {} template <class T> friend G mk(T); template <class T> friend struct S; friend struct F; template <class T> friend int pk(const G &, T); friend int pn(const G &); friend int operator+(const G &a, int k); };
struct F { static int f() { G x(2); return x.g; } };
template <class T> struct S { G m; S() : m(3) {} int f() { return m.g; } };
template <class T> G mk(T x) { return G(x); }
template <class T> int pk(const G &x, T) { return x.g; }
int pn(const G &x) { return x.g; }
int operator+(const G &a, int k) { return a.g + k; }
int run() { G a = mk(4); S<int> s; return F::f() * 1000 + s.f() * 100 + pk(a, 1) * 10 + pn(a) + (a + 1) * 10000; }
}
int main() { printf("%d %d\n", p1::run(), p2::run()); return 0; }
