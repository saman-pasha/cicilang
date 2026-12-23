/* what a second declaration takes (1.6.204): other scopes, a typedef of the same type, externs, the members of one declaration */
#include <stdio.h>
struct o { enum { A = 4 } m, n; struct t { int a; } p, *q; union { int i; float f; } u, v[2]; };
enum { E1 = 1 };
int g = 7;
static int f(int P) {
  enum { E1 = 5, B };
  typedef int t; typedef int t; typedef t u;
  extern int g; extern int g; int h(int); int h(int);
  struct s { int a; }; struct s; struct s x = { 3 };
  { enum { B = 30 }; struct s { char c[9]; }; int P = B; t t = P; x.a += t + (int) sizeof(struct s); }
  for (int i = 0; i < 2; i++) { enum { i = 6 }; int j = i; x.a += j; }
  for (int B = 0; B < 1; B++) { int k = B; x.a += k; }
  switch (P) { case 1: { enum { Z = 2 }; x.a += Z; } case 2: { enum { Z = 3 }; x.a += Z; } default: ; int B2 = B; x.a += B2; }
  return x.a + g + E1 + h(1);
}
int h(int k) { struct k { int k; } v = { k }; return v.k; }
int main(void) {
  struct o w = { A, 0, { 1 }, 0 };
  printf("%d %d %d %zu\n", f(1), w.m, w.p.a, sizeof w);
  return 0;
}
