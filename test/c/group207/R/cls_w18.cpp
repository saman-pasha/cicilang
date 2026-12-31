struct B; struct A { B *p;
  int f() { return p->x; }
  int g(B &b) { return b.x; }
  int h() { return (*p).x; }
  int i();
  int j(B *q) { q->m(); return sizeof(B); } };
struct B { int x; void m(); }; int A::i() { return p->x; }
