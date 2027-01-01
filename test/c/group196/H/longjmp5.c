/* functions that jump handed to calls that call them while they run: qsort's comparison, bsearch's, a program's own walk */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static int cmp(const void *a, const void *b) { int x = *(const int *)a, y = *(const int *)b; if (x < 0 || y < 0) longjmp(env, 1); return (x > y) - (x < y); }
static void each(const int *a, int n, void (*f)(int, void *), void *d) { for (int i = 0; i < n; i++) f(a[i], d); }
static void outer(const int *a, int n, void (*g)(int, void *), void *d) { if (n > 0) each(a, n, g, d); }
static void add(int v, void *d) { if (v == 7) longjmp(env, 7); *(int *)d += v; }
static void into(int v, void *d) { if (v == 9) longjmp(*(jmp_buf *)d, 2); }
static int sorted(int neg) { int *a = malloc(4 * sizeof *a); if (!a) return 1; for (int i = 0; i < 4; i++) a[i] = 4 - i - neg; if (setjmp(env)) { free(a); return -1; } qsort(a, 4, sizeof a[0], cmp); int r = a[0]; free(a); return r; }
static int found(void) { static const int t[] = { 1, 2, 3, -4 }; int k = 9; if (setjmp(env)) return -2; const int *p = bsearch(&k, t, 4, sizeof t[0], cmp); return p ? 1 : 0; }
static int summed(int last) { int a[] = { 1, 2, last }; volatile int s = 0; int t = 0; char *p = malloc(3); if (!p) return 1; if (setjmp(env)) { free(p); return -3; } outer(a, 3, add, &t); s = t; free(p); return s; }
static int local(int last) { jmp_buf e; int a[] = { 1, last }; if (setjmp(e)) return -4; each(a, 2, into, &e); return 4; }
int main(void) { printf("%d %d %d %d %d %d %d\n", sorted(0), sorted(3), found(), summed(3), summed(7), local(1), local(9)); return 0; }
