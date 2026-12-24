/* each element of a local array and each member of a copied record holds its own borrow; a constant loop is its passes */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct P { int *a, *b; };
struct Q { struct P in; const char *s; };
static int arr(void) { int a = 1; int *v[2] = { &a, 0 }; { int b = 2; v[1] = &b; printf("%d\n", *v[1]); v[1] = 0; } return *v[0]; }
static int rec(void) { int x = 1; struct P q; { int y = 2; struct P p = { &x, &y }; q = p; printf("%d\n", *q.b); q.b = &x; } return *q.a + *q.b; }
static int nest(void) { int x = 3; struct Q q = { { &x, &x }, "s" }; { int y = 2; struct Q r = q; r.in.b = &y; printf("%d %s\n", *r.in.b, r.s); q.in = r.in; q.in.b = 0; } return *q.in.a; }
static int two(void) { int a = 5; int *m[2][2] = { { &a, &a }, { 0, 0 } }; { int c = 6; m[1][0] = &c; printf("%d\n", *m[1][0]); m[1][0] = &a; } return *m[0][1] + *m[1][0]; }
static int loop(void) { char *v[3]; char *a = strdup("a"), *b = strdup("b"), *c = strdup("c"); v[0] = a; v[1] = b; v[2] = c; int n = 0; for (int i = 0; i < 3; i++) n += v[i][0]; for (int i = 0; i < 3; i++) free(v[i]); return n; }
int main(void) { printf("%d\n", arr()); printf("%d\n", rec()); printf("%d\n", nest()); printf("%d\n", two()); printf("%d\n", loop()); return 0; }
