extern "C" int printf(const char *, ...); extern "C" int puts(const char *);
struct A { void m() { puts(__PRETTY_FUNCTION__); } };
void f(int) { puts(__PRETTY_FUNCTION__); }
void g(A &) { puts(__PRETTY_FUNCTION__); }
template <class T> void t(T) { puts(__PRETTY_FUNCTION__); }
template <class T> struct V { void m() { puts(__PRETTY_FUNCTION__); } };
enum E { e1 };
int k(...) { return 4; }
namespace n {
template <class T> int k(T) { return 3; }
struct A { void m() { puts(__PRETTY_FUNCTION__); } };
void f(int) { puts(__PRETTY_FUNCTION__); }
void g(A &) { puts(__PRETTY_FUNCTION__); }
template <class T> void t(T) { puts(__PRETTY_FUNCTION__); }
template <class T> struct V { void m() { puts(__PRETTY_FUNCTION__); } };
enum E { e1 };
}
int main() {
  printf("%d %d\n", k(A()), k(n::A()));
  A a; n::A b; a.m(); b.m(); f(1); n::f(1); g(a); n::g(b); t(a); t(E()); n::t(a); n::t(b);
  V<A> v; V<n::A> w; n::V<A> x; n::V<n::A> y; v.m(); w.m(); x.m(); y.m();
}
