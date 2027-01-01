#include <stdio.h>
struct in { int a, b; }; typedef struct { short s; char t; } T; union un { int x; float y; }; typedef struct in IT;
struct out { struct in; int c; T; union un; };
struct deep { char lead; struct out; };
struct tag { IT; int z; };
int main(void) {
  struct out o = { { 1, 2 }, 3, { 4, 5 }, { 6 } }; struct out *p = &o;
  printf("%d %d %d %d %d %d %d\n", o.a, o.b, o.c, p->s, p->t, p->x, (int)sizeof o);
  struct deep d = { 'l', { { 7, 8 }, 9 } }; d.b++; d.y = 1.0f; printf("%c %d %d %d %d %d\n", d.lead, d.a, d.b, d.c, d.x, (int)sizeof d);
  struct tag t = { { 1, 2 }, 3 }; t.a = 5; printf("%d %d %d %d\n", t.a, t.b, t.z, (int)__builtin_offsetof(struct tag, b)); struct out q = { .b = 4, .c = 5 }; printf("%d %d %d\n", q.a, q.b, q.c); return 0; }
