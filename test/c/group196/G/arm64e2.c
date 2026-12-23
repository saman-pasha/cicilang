typedef int (*F)(int); int g(int); extern int h(const char *, ...); static int s(int a) { return a; }
struct S { F f; int n; F a[2]; }; struct S gs = { g, 1, { s, 0 } }; F tab[] = { g, s }; void *vp = (void *)g; const F cf = s; F *pp = tab;
int c1(struct S *p, int i) { return p->f(i) + p->a[1](i) + (*pp)(i) + (i ? g : s)(i); }
int c2(F a, F b) { return a == b; } int c3(F a) { return a != 0; } int c4(F a) { return !a; }
void *c5(F a) { return (void *)a; } F c6(void *p) { return (F)p; } long c7(F a) { return (long)a; } F c8(long l) { return (F)l; } typedef void (*V)(void); V c9(F a) { return (V)a; }
int c10(void) { F l = g; int (*q)(const char *, ...) = h; return l(1) + q("a", 2) + s(3) + (*l)(4) + (&g)(5); }
extern void qsort(void *, unsigned long, unsigned long, int (*)(const void *, const void *)); static int cmp(const void *a, const void *b) { return 0; } void c11(int *p) { qsort(p, 1, 4, cmp); }
F c12(int i) { static F st[2] = { g, s }; return st[i]; }
