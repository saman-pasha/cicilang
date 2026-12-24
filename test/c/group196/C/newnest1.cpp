#include <stdio.h>
struct S { struct Impl; struct In { int w; In(int a) : w(a) { } }; int r; S(); ~S(); void g(); static int st(); }; struct S::Impl { int v; int k() { return v; } };
S::S() { Impl *q = new Impl; q->v = 3; r = q->k(); delete q; }
S::~S() { In *q = new In(7); printf("%d\n", q->w); delete q; }
void S::g() { Impl *q = new Impl{4}; S::Impl *z = new S::Impl{5}; Impl *a = new Impl[2]; a[1].v = 6; r = q->v * 100 + z->k() * 10 + a[1].v; delete q; delete z; delete[] a; }
int S::st() { In *q = new In{8}; int k = q->w; delete q; return k; }
int main() { { S s; printf("%d\n", s.r); s.g(); printf("%d %d\n", s.r, S::st()); } return 0; }
