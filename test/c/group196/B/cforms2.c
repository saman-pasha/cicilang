#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <stdarg.h>
#include <math.h>
struct __attribute__((packed)) P { char c; int i; }; struct P gp;
int ab(unsigned u, long l, double d) { return abs(u) + abs(l) + abs(d) + (int)fabs(3); }
int *pk(void) { return &gp.i; }
int xo(void) { return 2 ^ 16; }
int xp(void) { return 10 ^ 3; }
void sp(int i) { const char *s = "ab" + i; const char *t = "ab" + 'c'; (void)s; (void)t; }
int so(int a[10]) { return sizeof(a) + sizeof(a) / sizeof(a[0]); }
void st(char *d, char *s, int n) { strncat(d, s, sizeof(d)); memcpy(d, s, sizeof d); memset(d, 0, sizeof(d)); memcmp(d, s, n < 3); }
int mc(void) { return 'ab' + 'abcde'; }
void nn(void) { *(volatile int *)0 = 1; *(int *)0 = 1; strcpy(0, "a"); }
int sw(int i) { switch (i) { int k = 3; case 1: return k; } switch (i); return 0; }
void *ip(int i, void *p) { char c = (char)p; int j = (int)p; void *q = (void *)i; long *lp = (long *)i; (void)c; (void)lp; return j ? q : 0; }
int cmp(int *a, long *b, char *c, void (*f)(void)) { return (a == b) + (a < b) + (a == 3) + (c == 'a') + (f == a) + (a > 0) + (a == 0); }
int cond(int i, int *a, long *b) { int *x = i ? a : b; int *y = i ? a : 3; return *x + *y; }
struct S1; void vis(struct NotSeen *p); extern int exi = 3; static int unusedf(void); int cs = sizeof(void); 
void va(int n, ...) { va_list ap; va_start(ap, ap); va_end(ap); } void va2(char c, ...) { va_list ap; va_start(ap, c); int x = va_arg(ap, char); float f = va_arg(ap, float); va_end(ap); (void)x; (void)f; }
int addr(int x) { int f(int); if (f) return 1; if (&x) return 2; if (!f) return 3; char b[3]; if (b) return 4; return b == 0; }
int self(int x) { int y = y; x = x; if (x == x) return 1; if (x != x) return 2; return x < x; }
int logic(int a, int b) { return a && 5 || b & 1 == 0 && a || b; }
int bits(int a) { return a & 1 << 2 + 1 | a == 3; }
unsigned long long sh(int a) { return (a << 33) + (a >> -1) + (1 << 31) + (1u << 32) + (a << 32); }
int unr(unsigned u, unsigned char c) { return (u >= 0) + (c > 255) + (c == 300) + (c < 0) + (u < 0) + (u > -1) + (c >= 0); }
int rl(void) { int l; return l; }
void ff(void) { printf("%s", 3); printf("%d"); printf("%d", 1, 2); printf("%z", 1); printf("%n", 1); printf("abc%"); printf("%*d", 1L, 2); printf("%.*s", 3, 4); scanf("%d", 3); scanf("%s", (int *)0); printf("%hhd", 3); printf("%c", "a"); printf("%p", 3); printf("%f", 3); printf("%ld", 3); printf(0); char *f = "a"; printf(f); }
