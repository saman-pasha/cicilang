extern "C" int printf(const char *, ...);
int a(int *) { return 1; } int a(const int *) { return 2; }
struct C { int z; int y[2]; int f() const { return a(&z) * 10 + a(y); } }; C gc;
template <class T> int t(T &x) { const T &r = x; const auto &s = x; auto &u = x; return a(&r.z) * 100 + a(&s.z) * 10 + a(&u.z); }
int main() { C c; const C &r = c; const auto &s = c; auto &u = c; const C cc = { 1 }; auto &v = cc; const auto *p = &c; auto *q = &cc; const auto e = c;
  struct { int z; } n; const auto &rn = n; auto &un = n; struct L { int z; } l; const auto &rl = l; const L &sl = l;
  printf("%d %d %d %d %d %d %d\n", a(&r.z), a(&s.z), a(&u.z), a(&v.z), a(&p->z), a(&q->z), a(&e.z)); printf("%d %d %d %d\n", a(&rn.z), a(&un.z), a(&rl.z), a(&sl.z)); printf("%d %d %d\n", t(c), t(cc), cc.f());
  auto f = [](const auto &m, auto &w) { return a(&m.z) * 10 + a(&w.z); }; printf("%d %d\n", f(c, c), f(cc, cc)); return 0; }
