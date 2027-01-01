int printf(const char *, ...);
typedef float f4 __attribute__((ext_vector_type(4))); typedef int i3 __attribute__((ext_vector_type(3)));
#define P p
struct B { f4 a[2]; i3 t; } g; struct x { int x, xy; };
int main(void) { f4 a[2] = {{1, 2, 3, 4}, {5, 6, 7, 8}}, *p = a; p->x = 9; P->yz += p->xy; p++; P->w++; (p - 1)->hi *= 2; struct B *q = &g; q->a[1].xy = p->zw; q->t.lo += 3; q->t.x++; struct x s = {1, 2}, *sp = &s; { struct x *p = sp; p->xy += p->x; }
  printf("%g %g %g %g | %g | %g %g | %d %d | %d | %g\n", (double)a->x, (double)a->y, (double)a->z, (double)a->w, (double)a[1].w, (double)g.a[1].x, (double)g.a[1].y, g.t.x, g.t.y, s.xy, (double)p->s0); return 0; }
