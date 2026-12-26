#include <cstdio>
struct S { int s; S(int x) : s(x) { printf("c%d ", x); } S(const S &o) : s(o.s) { printf("C%d ", s); } S(S &&o) : s(o.s) { printf("M%d ", s); o.s = -1; } ~S() { printf("~%d ", s); }
  S &operator=(const S &o) { s = o.s; printf("=C%d ", s); return *this; } S &operator=(S &&o) { s = o.s; o.s = -2; printf("=M%d ", s); return *this; } };
S mk(int x) { return S(x); }
void byv(S x) { printf("v%d ", x.s); } void f(const S &x) { printf("cl%d ", x.s); } void f(S &&x) { printf("rr%d ", x.s); }
struct H { S a, b; H(S &x) : a([](S &y) -> S & { return y; }(x)), b([&]() -> S && { return static_cast<S &&>(x); }()) {} };
struct A { S a; int k; };
S ret(S &x) { return [&]() -> S & { return x; }(); }
S ret2(bool c, S &x) { return c ? [&]() -> S & { return x; }() : mk(9); }
int main(int argc, char **) {
  bool c = argc == 1; S s(1);
  { S a = [](S &x) -> S & { return x; }(s); S b([](S &x) -> S && { return static_cast<S &&>(x); }(s)); printf("%d %d %d\n", a.s, b.s, s.s); s.s = 1; }
  { H h(s); printf("%d %d %d\n", h.a.s, h.b.s, s.s); s.s = 1; }
  { A a{[&]() -> S & { return s; }(), 2}; S r[2] = {[&]() -> S & { return s; }(), mk(3)}; printf("%d %d\n", a.a.s, r[0].s); }
  byv([&]() -> S & { return s; }()); byv(c ? [&]() -> S & { return s; }() : mk(4)); printf("\n");
  { S q = ret(s); S w = ret2(c, s), z = ret2(!c, s); printf("%d %d %d\n", q.s, w.s, z.s); }
  { S *p = new S([&]() -> S & { return s; }()); printf("%d\n", p->s); delete p; }
  { S q(5); q = [&]() -> S & { return s; }(); q = c ? [&]() -> S & { return s; }() : mk(6); S &r = [&]() -> S & { return s; }(); r.s = 8; printf("%d %d\n", q.s, s.s); }
  { auto t = [&]() -> S & { return s; }(); auto &u = c ? [&]() -> S & { return s; }() : s; u.s = 7; printf("%d %d\n", t.s, s.s); }
  { S v = (c, [&]() -> S & { return s; }()); f((c, [&]() -> S & { return s; }())); printf("%d\n", v.s); }
  try { throw [&]() -> S & { return s; }(); } catch (S &e) { printf("e%d ", e.s); }
  printf("\nend "); }
