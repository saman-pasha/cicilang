extern "C" int printf(const char *, ...);
struct S { S *self; int k; S(int k) : self(this), k(k) {} S(const S &o) : self(this), k(o.k + 100) {} ~S() { printf("~%d ", k); } };
struct T { T *self; int k; T(int k) : self(this), k(k) {} };
struct Sh { int *c; Sh(int *c) : c(c) { ++*c; } Sh(const Sh &o) : c(o.c) { ++*c; } ~Sh() { --*c; } Sh &operator=(const Sh &o) { ++*o.c; --*c; c = o.c; return *this; } };
int cnt(int *p) { Sh w = Sh(p); auto v = Sh(p); if (*p != 2) return -1; Sh u = w, t = (Sh(p)); return *p; }
int main() {
  {
    S a = S(1); S b(S(2)); S c{S(3)}; const S f = S(6); auto g = S(7); S j = (S(11)); S k[2] = {S(12), S(13)}; static S l = S(14); S m = {15}; S o = (S) 17; S p = static_cast<S>(18);
    T t = T(1); auto u = T(2);
    printf("%d%d%d%d%d%d%d%d%d%d%d%d %d%d\n", a.self == &a, b.self == &b, c.self == &c, f.self == &f, g.self == &g, j.self == &j, k[0].self == &k[0], k[1].self == &k[1], l.self == &l, m.self == &m, o.self == &o, p.self == &p, t.self == &t, u.self == &u);
    for (S q = S(20); q.k < 22; q.k++) printf("%d ", q.k);
    if (S r = S(30); r.k) printf("%d ", r.k);
  }
  int a = 0, b = 0;
  { Sh x(&a), y(&b), z = x; y = x; if (a != 3 || b) return 1; Sh w = Sh(&b); if (b != 1) return 2; }
  printf("%d %d %d\n", a, b, cnt(&a));
}
