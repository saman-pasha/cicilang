/* the value of an assignment to a bit-field and of its prefix step is the value that it holds (C17 6.5.16/3; 1.6.214) */
#include <stdio.h>
enum e { A, B, C, D9 = 9 }; struct S { signed char c : 3; long long l : 40; unsigned long long u : 33; enum e k : 2; _Bool t : 1; unsigned x : 32; short h : 9; };
int main(void) { struct S s = {0}, *p = &s; int a = s.c = 7; long long b = s.l = 1LL << 39; unsigned long long c = p->u = ~0ULL; int d = p->k = 7; int e = s.t = 5; unsigned f = s.x = 7u; int g = s.h = 300;
  printf("%d %lld %llu %d %d %u %d\n", a, b, c, d, e, f, g); struct { unsigned c : 5; int b : 3; } q = {31, 3}; int i = ++q.c, j = ++q.b, k = q.c--, l = --q.b, m = (q.b -= 1), n = q.c += 100; printf("%d %d %d %d %d %d %u %d\n", i, j, k, l, m, n, q.c, q.b);
  if ((q.b = 8)) printf("no\n"); while ((q.c = 32)) break; a = b = q.b = 5; printf("%d %lld %d\n", a, b, q.b); q.c = q.b = 6; printf("%u\n", q.c); return (q.b = 5) + 3; }
