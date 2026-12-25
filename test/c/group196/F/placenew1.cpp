#include <new>
extern "C" int printf(const char *, ...);
struct B { B(int i) : k(i) { printf("B%d\n", k); } ~B() { printf("~B%d\n", k); } int k; };
struct V { virtual int f() { return 3; } virtual ~V() {} };
alignas(16) char buf[64];
B &one() { static B *p = new (buf) B(1); return *p; }
int main() {
  B *b = new (buf + 32) B(2);
  printf("%d %d\n", one().k, b->k);
  b->~B();
  static char st[16];
  V *v = new (st) V;
  printf("%d\n", v->f());
  void *p = ::operator new(sizeof(B));
  B *c = new (p) B(3);
  c->k++;
  c->~B();
  ::operator delete(p);
  char *m = new char[80];
  B *d = new (m) B(5);
  B *e = new (m + 8) B(6);
  d->~B();
  e->~B();
  delete[] m;
  B *g;
  { void *q = ::operator new(sizeof(B)); g = new (q) B(7); }
  g->~B();
  ::operator delete(g);
}
