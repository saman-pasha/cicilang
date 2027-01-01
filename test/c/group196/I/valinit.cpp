#include <cstdio>
#include <new>
class bog { public: int k; int j; bog() = default; bog(int q) : k(q) { } };
struct bug { int k = 3; int z; bug() = default; bug(int q) : k(q) { } };
struct big { bog b; bug g; int n; };
struct der : bog { int m; der() = default; der(int q) : bog(q), m(q) {} };
struct va { va(int x) : x(x) {} int x; };
struct ab : virtual va { virtual int f() = 0; int b = 18; };
struct ac : ab { ac() : va(15) {} int f() { return x; } };
struct st { int d = 1; };
struct ab2 : st, virtual va { virtual int g() = 0; };
struct ac2 : ab2 { ac2() : va(16) {} int g() { return x + d; } };
static int sum(bog b) { return b.k + b.j; }
static bog mk() { return {}; }
static bog mk2() { return bog{}; }
struct mem { bog b{}; bog c = {}; mem() {} };
int dirt() { volatile int a[64]; for (int i = 0; i < 64; i++) a[i] = 77 + i; return a[5]; }
int f1() { bog g{}; bog q = {}; return g.k + g.j + q.k + q.j; }
int f2() { bug b{}; return b.k * 10 + b.z; }
int f3() { bog *p = new bog{}; bog *r = new bog(); int x = p->k + p->j + r->k + r->j; delete p; delete r; return x; }
int f4() { big b{}; big c = {}; return b.b.k + b.b.j + b.g.k + b.g.z + b.n + c.b.j + c.g.z; }
int f5() { der d{}; return d.k + d.j + d.m; }
int f6() { return sum({}) + sum(bog{}) + sum(bog()); }
int f7() { bog a = mk(), b = mk2(); return a.k + a.j + b.k + b.j; }
int f8() { bog a[3] = {}; bog c[2]{}; int t = 0; for (auto &x : a) t += x.k + x.j; for (auto &x : c) t += x.k + x.j; return t; }
int f9() { mem m; return m.b.k + m.b.j + m.c.k + m.c.j; }
int f10() { bog *p = new bog; p->k = 4; alignas(bog) char buf[sizeof(bog)]; bog *q = new (buf) bog; q->j = 3; int x = p->k + q->j; delete p; return x; }
int f11() { ac c; ac2 d; return c.f() + c.b + d.g(); }
int main() {
  char *raw = new char[64]; for (int i = 0; i < 64; i++) raw[i] = 0x55; delete[] raw;
  int (*fs[])() = {f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11};
  for (auto f : fs) { dirt(); printf("%d\n", f()); }
  alignas(bog) char buf[sizeof(bog)]; for (char &c : buf) c = 1; bog *q = new (buf) bog{}; printf("%d %d\n", q->k, q->j);
  return 0;
}
