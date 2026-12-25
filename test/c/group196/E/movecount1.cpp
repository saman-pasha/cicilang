extern "C" int printf(const char *, ...);
static int cc, mm, dd; struct T { int v; T(int x = 0) : v(x) {} T(const T &o) : v(o.v) { ++cc; } T(T &&o) : v(o.v) { o.v = -1; ++mm; } ~T() { ++dd; } };
struct A { T a; int k; }; struct Dt { int id; ~Dt() { dd += 100; } };
static void say(const char *n) { printf("%s c%d m%d d%d\n", n, cc, mm, dd); cc = mm = dd = 0; }
A mk(int k) { return A{T(k), k}; } T mt(int k) { return T(k); } Dt md(int k) { return Dt{k}; }
struct C1 { A a; C1(int k) : a(mk(k)) {} }; struct C2 { T b; C2(int k) : b(mt(k)) {} }; struct C3 { Dt d; C3(int k) : d(md(k)) {} }; struct C4 { A a; T b; Dt d; C4(const A &o) : a(o), b(o.a), d{4} {} C4(const C4 &) = default; };
struct C5 { A arr[2]; C5(const A &o, A &&p) : arr{o, static_cast<A &&>(p)} {} }; struct C6 { A arr[2]; C6(int k) : arr{mk(k), mk(k + 1)} {} }; struct C7 { A a{T(1), 2}; T b = mt(3); Dt d = md(2); };
int main() { { C1 c(1); } say("1"); { C2 c(1); } say("2"); { C3 c(1); } say("3"); { A t = mk(1); C4 c(t); C4 d = c; } say("4"); { A t = mk(1); C5 c(t, mk(2)); C5 d = c; } say("5"); { C6 c(1); } say("6"); { C7 c; C7 *p = new C7; delete p; } say("7");
 { A *p = new A(mk(6)); A *q = new A(*p); A *r = new A{T(1), 2}; A *s = new A[2]{*p, mk(3)}; delete p; delete q; delete r; delete[] s; } say("new"); try { throw mk(1); } catch (A &x) { } say("throw"); { AA: A x[2] = {mk(1), {T(2), 1}}; A y = x[0]; } say("arr"); return 0; }
