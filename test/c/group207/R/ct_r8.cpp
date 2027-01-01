#include <cstdio>
#include <optional>
namespace n1 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; ~C() { } C w(const S &k) { s += k.v; return *this; } };
int go() { return C().w("z").w("w").s - 'z' - 'w'; }
}
namespace n2 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; C w(const S &k) { s += k.v; return *this; } };
int go() { return C().w("z").w("w").s - 'z' - 'w'; }
}
namespace n3 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; ~C() { } C w(S k) { s += k.v; return *this; } };
int go() { return C().w("z").w("w").s - 'z' - 'w'; }
}
namespace n4 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; ~C() { } C w(const S &k) { s += k.v; return *this; } };
int go() { C c; return c.w("z").w("w").s - 'z' - 'w'; }
}
namespace n5 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; ~C() { } C w(const S &k) { s += k.v; return *this; } int g(const S &k) { return s + k.v; } };
int go() { C c; return c.w("z").g("w") - 'z' - 'w'; }
}
namespace n6 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; ~C() { } C w(const S &k) { s += k.v; return *this; } }; C mk() { return C(); }
int go() { return mk().w("w").s - 'w'; }
}
namespace n7 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; ~C() { } C w(const S &k) { s += k.v; return *this; } }; C mk() { return C(); }
int go() { return mk().w("w").w("z").w("w").s - 'w' - 'w' - 'z'; }
}
namespace n8 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 0; ~C() { } C w(const S &k, int n = 2) { s += k.v * n; return *this; } }; C mk() { return C(); }
int go() { return mk().w("w").w("z", 3).w("w").s - 4 * 'w' - 3 * 'z'; }
}
namespace n9 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 1; ~C() { s = 0; } int f(const S &k) { return s + k.v; } int g(S k) { return s + k.v; } }; C mk() { return C(); }
int go() { int (C::*pf)(const S &) = &C::f; int (C::*pg)(S) = &C::g; return (mk().*pf)("w") + (mk().*pg)("w") - 2 * 'w'; }
}
namespace n10 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 1; ~C() { s = 0; } int operator+(const S &k) { return s + k.v; } int operator[](const S &k) { return s + k.v; } int operator()(const S &k, int n = 2) { return s + k.v * n; } bool operator==(const S &k) { return s + k.v == 120; } int operator=(const S &k) { return s + k.v; } }; C mk() { return C(); }
int go() { return (mk() + "w") + mk()["w"] + mk()("w") + (mk() == "w") + (mk() = "w") - 5 * 'w'; }
}
namespace n11 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 1; ~C() { s = 0; } virtual int f(const S &k) { return s + k.v; } }; struct D : C { int f(const S &k) override { return s + 2 * k.v; } }; C mk() { return C(); } D md() { return D(); }
int go() { return mk().f("w") + md().f("w") + md().C::f("w") - 4 * 'w'; }
}
namespace n12 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct T { int n; ~T() { n = 0; } }; struct C { int s = 1; ~C() { s = 0; } int f(T t, const S &k) { return s + k.v + t.n; } template <class U> int h(const U &u, const S &k) { return s + u.n + k.v; } }; C mk() { return C(); } T mt(int n) { return T{ n }; }
int go() { return mk().f(mt(3), "w") + mk().h(mt(4), "w") - 2 * 'w'; }
}
namespace n13 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 1; ~C() { s = 0; } C &r(const S &k) { s += k.v; return *this; } int g(const S &k) const { return s + k.v; } }; C mk() { return C(); }
int go() { return mk().r("a").r("b").g("c") - 'a' - 'b' - 'c' + (true ? mk() : C()).g("w") - 'w'; }
}
namespace n14 {
struct S { int v; ~S() { v = -1; } S(const char *p) : v(p[0]) { } }; struct C { int s = 1; ~C() { s = 0; } C w(const S &k) { C c; c.s = s + k.v; return c; } }; C mk() { return C(); }
int go() { int n = mk().w("a").w("b").w("c").s; for (int i = 0; i < 2; i++) n += mk().w("a").s; return n - 'a' - 'b' - 'c' - 2 * 'a'; }
}
namespace n15 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 1; ~C() { s = 0; } int f(const S &k) { return s + k.v; } int g(S k) { return s + k.v; } }; C mk() { return C(); }
int go() { int (C::*pf)(const S &) = &C::f; int (C::*pg)(S) = &C::g; C c, *q = &c; return (c.*pf)("w") + (c.*pg)("w") + (q->*pf)("w") + (q->*pg)("w") - 4 * 'w'; }
}
namespace n16 {
struct S { int v; S(const char *p) : v(p[0]) { } }; struct C { int s = 1; ~C() { s = 0; } int f(const S &k) { return s + k.v; } int g(S k) { return s + k.v; } }; C mk() { return C(); }
int go() { int (C::*pf)(const S &) = &C::f; int (C::*pg)(S) = &C::g; return (mk().*pf)("w") + (mk().*pg)("w") - 2 * 'w'; }
}
namespace n17 {
template<class P> int r(P p){ std::optional<int> o(5); return *o; }
int go(){ return r(2); }
}
namespace n18 {
template<class P> int r(P p){ std::optional<int> o = 5; o = 6; return *o; }
int go(){ return r(2); }
}
namespace n19 {
int r(int p){ std::optional<int> o(5); return *o; }
int go(){ return r(2); }
}
namespace n20 {
template<class P> std::optional<int> r(P p){ return 5; }
int go(){ return *r(2); }
}
namespace n21 {
template<class P> int r(P p){ std::optional<P> o(5); return *o; }
int go(){ return r(2); }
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
}
