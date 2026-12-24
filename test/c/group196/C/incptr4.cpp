#include <stdio.h>
struct Fwd; Fwd *mk(); void use(Fwd *); void any(void *); struct D; struct A { int a; }; void ta(A *); struct D : A { int d; }; void t3(D *d) { ta(d); A *x = d; x->a++; }
class K; struct K *k1; class K *k2 = k1; Fwd *f0 = 0; const Fwd *f1 = f0; typedef struct Opq Opq; Opq *o0; struct Opq *o1 = o0;
struct S { struct In; int v; int get(In *i); }; struct S::In { int w; }; int S::get(In *i) { S::In *j = i; const In *k = j; return k->w + v; }
int main() { use(mk()); any(mk()); void *v = mk(); Fwd *f = static_cast<Fwd *>(v); Fwd *g = f; D d; d.a = 1; d.d = 2; t3(&d); S s = { 4 }; S::In i = { 5 }; printf("%d %d %d %d %d\n", f != g, d.a, k2 == k1, s.get(&i), o1 == o0); return f1 != 0; }
Fwd *mk() { return 0; } void use(Fwd *) { } void any(void *) { } void ta(A *a) { a->a += 10; }
