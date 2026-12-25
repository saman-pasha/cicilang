#include <stdbool.h>
#include <string.h>
#include <stdio.h>
struct S { const char *name; int a[3]; };
int f1(char c, short s, _Bool b, unsigned char u, float f, long l) { return *c + *s + *b + *u + *f + *l; }
bool g1(int n); int f2(void) { return *g1(3); }
void f3(struct S *p, char *q) { p->name += "mul"; q += "x"; p->name = p->name + "mul"; }
int f5(int v) { return (enum color)v + (int)(enum color2)3; }
int add(int a, int b); int f14(void) { return add[0] + printf[0] + strlen[2]; }
void f6(void) { int z = add; z = strlen; z = memcpy; }
int k1 = strlen;
void h(int w); void f7(void) { h((void)0); size_t i; i = 1.5; for (i = 2.5; i < 3; i++) { } }
void f8(char *r, const char *s, size_t len) { memset(r, 0, len != 2); memcpy(r, s, len < 1); if (r == *NULL) { } }
struct inc; int f10(struct inc *q); int f9(struct inc *p, int n) { struct inc x; return f10(&x) + (p == &x); }
