extern "C" int printf(const char *, ...);
#include <utility>
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } S &operator=(const S &o) { v = o.v; printf("=%d ", v); return *this; } ~S() { printf("~%d ", v); } int g() const { return v; } S *me() { return this; } };
struct Vb { int k = 5; virtual ~Vb() { printf("V%d ", k); } virtual int f() const { return 1; } }; struct Vd : Vb { int f() const override { return 2; } }; Vd vd() { return Vd(); }
S mk(int x) { return S(x); } void line(const char *w) { printf("%s\n", w); } int two(const S &a, const S &b) { return a.v * 10 + b.v; } const S &pass(const S &a) { return a; }
struct H { S s; H() : s(static_cast<S &&>(mk(4))) {} }; S ret() { return static_cast<S &&>(mk(6)); } S rc(bool c, S &q) { return c ? mk(6).me()->v > 0 ? q : mk(1) : static_cast<const S &>(mk(7)); }
int gi = static_cast<const S &>(mk(5)).v; const S &gr = static_cast<const S &>(mk(55)); S gs = static_cast<S &&>(mk(56));
template <class T> int tt(T) { T a = static_cast<T &&>(mk(3)); return static_cast<const T &>(mk(4)).g() + a.v; }
void th(int k) { if (k) throw k; }
int main() {
  bool t = gi; S q(9); line("0");
  { const S &a = (const S &)mk(1); line("1"); } line("");
  { S &&a = (S &&)mk(2); a.v = 7; line("2"); } line("");
  { S a((S &&)(t ? mk(1) : mk(2))); line("3"); } line("");
  { S a((const S &)(t ? q : mk(2))); line("4"); } line("");
  { S &&a = static_cast<S &&>(static_cast<S &&>(mk(3))); line("5"); } line("");
  { S &&a = static_cast<S &&>(S(3)); line("6"); } line("");
  { S a = static_cast<S &&>(S(3)); line("7"); } line("");
  { printf("%d ", two(static_cast<const S &>(mk(3)), static_cast<S &&>(mk(4)))); line("8"); } line("");
  { static_cast<S &&>(mk(3)); line("9"); } line("");
  { (void)static_cast<const S &>(mk(3)); line("A"); } line("");
  { q = static_cast<S &&>(mk(8)); line("B"); } line("");
  { H h; line("C"); } { S r = ret(); line("D"); } { S r = rc(false, q); S z = rc(true, q); line("E"); } line("");
  { if (static_cast<S &&>(mk(3)).v) line("F"); while (static_cast<const S &>(mk(3)).v != 3) ; line("G"); } line("");
  { printf("%d ", tt(S(1))); line("H"); } line("");
  { S a = std::move(mk(5)); const S &b = pass(static_cast<const S &>(mk(6))); line("I"); } line("");
  { const Vb &b = static_cast<const Vb &>(vd()); printf("%d ", b.f()); line("J"); printf("%d ", static_cast<const Vb &>(vd()).f()); line("K"); } line("");
  try { two(static_cast<const S &>(mk(3)), (th(4), mk(5))); } catch (int k) { line("L"); }
  { int n = 0; for (S a = static_cast<S &&>(mk(1)); a.v < 3; a = static_cast<S &&>(mk(a.v + 1))) n++; line("N"); } line("");
  { auto l = [](int x) { return static_cast<S &&>(mk(x)).g(); }; printf("%d ", l(3)); line("O"); } line("");
  { const S &a = static_cast<const S &>(mk(1)), &b = static_cast<const S &>(mk(2)); line("Q"); } line("");
  { S a[2] = {static_cast<S &&>(mk(1)), t ? mk(2) : q}; line("R"); } line("");
  { S *p = new S(static_cast<S &&>(mk(1))); line("S"); delete p; } line("");
}
