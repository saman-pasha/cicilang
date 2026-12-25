// a cast of a value to a class whose constructor takes another class made of it: one user conversion in the argument
extern "C" int printf(const char *, ...);
struct Tr { int v; Tr(int k) : v(k) { printf("make %d\n", v); } Tr(const Tr &o) : v(o.v) { printf("copy %d\n", v); } ~Tr() { printf("end %d\n", v); } };
struct Wr { Tr t; Wr(Tr x) : t(x) {} };
struct Tc { int v; Tc(int k) : v(k) {} operator int() const { return v; } };
struct Wc { Tc t; Wc(Tc x) : t(x) {} };
struct Tm { int v; Tm(int k) : v(k) {} };
struct Wm { Tm t; explicit Wm(const Tm &x) : t(x) {} Wm(const Wm &) = default; Wm(Wm &&) = default; };
const Tr made(int k) { return Tr(k); }
int main() {
  Wr y(1);
  y = Wr(5);
  Wr a = (Wr)6;
  Wr b = static_cast<Wr>(7);
  Wc c = Wc(8);
  Wm m = Wm(9);
  Tr u(20);
  u = made(21);
  Tr w = made(22);
  printf("%d %d %d %d %d %d %d\n", y.t.v, a.t.v, b.t.v, c.t.v, m.t.v, u.v, w.v);
  return 0;
}
