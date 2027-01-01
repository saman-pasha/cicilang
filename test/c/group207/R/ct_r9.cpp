#include <cstdio>
#include <string>
#include <typeinfo>
namespace n1 {
struct C { std::string s = "a"; std::string f(std::string k) const { return s + k; } int g(const std::string &k, double d, int &r) { r++; return s.size() + k.size() + int(d * 2); } void h(std::string &&k) { s = std::move(k); } virtual int v(std::string k) { return k.size(); } }; struct D : C { int v(std::string k) override { return 10 + k.size(); } };
int go() { C c; D d; C *p = &d; auto f = &C::f; auto g = &C::g; auto h = &C::h; auto v = &C::v; int r = 0; std::string t = "tt"; std::string x = (c.*f)("bcd"); std::string y = (p->*f)(t); int n = (c.*g)("xy", 2, r) + (c.*g)(t, 1.5f, r); (c.*h)("moved"); (c.*h)(std::move(t)); return x == "abcd" && y == "att" && r == 2 && n == 3 + 4 + 3 + 3 && c.s == "tt" && (p->*v)("abc") == 13 && (c.*v)("abc") == 3 ? 0 : 1; }
}
namespace n2 {
struct Z { int n; Z(int k) : n(k) { } Z(const Z &z) : n(z.n) { } }; Z operator+(const char *p, const Z &z) { return Z(p[0] + z.n); }
struct B { int k; B(const Z &z) : k(z.n) { } B(const char *) : k(-1) { } }; struct C : B { C(const Z &m) : B("a" + m) { } };
int go() { C c(Z(2)); return c.k - 'a'; }
}
namespace n3 {
struct B { int k; B(const std::string &z) : k(z.size()) { } B(const char *) : k(-1) { } }; struct C : B { C(const std::string &m) : B("app: " + m) { } };
int go() { C c("xy"); return c.k; }
}
namespace n4 {
struct B { int k; B(const std::string &z) : k(z.size()) { } B(const char *) : k(-1) { } }; struct C { B b; C(const std::string &m) : b("app: " + m) { } C(int, std::string m) : b(m + "x") { } C(char, std::string m) : b(m + m + "z") { } };
int go() { C c("xy"), d(1, "zz"), e('c', "z"); return c.b.k + d.b.k * 10 + e.b.k; }
}
namespace n5 {
struct B { int k; B(const std::string &z) : k(z.size()) { } B(const char *) : k(-1) { } }; int f(const std::string &m) { return m.size(); } int f(const char *) { return -1; }
int go() { std::string m = "xy"; B b("app: " + m); B c{"app: " + m}; return f("a" + m) + b.k + c.k; }
}
namespace n6 {
struct B { int b = 2; virtual ~B() { } }; struct Pr : private B { }; struct Po : protected B { }; struct Pu : public B { }; struct Q { int q = 3; }; struct M : public Q, private B { }; class K : B { }; struct V : private virtual Q { }; struct W : virtual Q { };
template <class T, class H> int t() { try { throw T(); } catch (H &) { return 1; } catch (...) { return 0; } }
template <class T, class H> int p() { static T x; try { throw &x; } catch (H *) { return 1; } catch (...) { return 0; } }
int go() { printf("%d%d%d%d%d%d%d%d\n", t<Pr, B>(), t<Po, B>(), t<Pu, B>(), t<M, B>(), t<M, Q>(), t<K, B>(), t<V, Q>(), t<W, Q>()); printf("%d%d%d%d%d%d%d%d\n", p<Pr, B>(), p<Po, B>(), p<Pu, B>(), p<M, B>(), p<M, Q>(), p<K, B>(), p<V, Q>(), p<W, Q>()); return 0; }
}
namespace n7 {
struct P { int p = 1; }; struct Q { int q = 2; }; struct R : P, Q { };
int go() { static R r; int n = 0; try { throw &r; } catch (Q *const &q) { n = q->q; } try { throw &r; } catch (Q *&q) { n = n * 10 + q->q; q = nullptr; } try { throw &r; } catch (R *&q) { n = n * 10 + q->q; } try { throw &r; } catch (const Q *const &q) { n = n * 10 + q->q; } return n % 251; }
}
namespace n8 {
struct P { int p = 1; }; struct Q { int q = 2; }; struct R : P, Q { };
int go() { static R r; int n = 0; try { throw &r; } catch (P *const &q) { n = q->p; } try { throw &r; } catch (void *const &q) { n = n * 10 + (q == &r); } try { throw 5; } catch (const int &q) { n = n * 10 + q; } try { throw (int *)0; } catch (int *&q) { n = n * 10 + (q == nullptr); } try { throw nullptr; } catch (int *const &q) { n = n * 10 + (q == nullptr); } return n % 251; }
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
}
