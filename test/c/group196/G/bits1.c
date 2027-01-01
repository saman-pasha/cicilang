#include <stdio.h>
struct A { char c; int a : 30; }; struct B { long l; int a : 3; int : 0; char d; int e : 31; short f : 9; }; struct C { int a : 20; int b : 20; }; struct D { short s; long b : 60; int k; }; struct __attribute__((packed)) E { char c; int a : 30; int b : 9; };
static void h(const char *n, const void *p, int k) { printf("%s", n); for (int i = 0; i < k; i++) printf(" %02x", ((const unsigned char *)p)[i]); puts(""); }
#define Z(T, x) T x; __builtin_memset(&x, 0, sizeof x);
struct A ga = { 1, 0x12345678 }; struct C gc = { 0x12345, 0x3456 }; struct D gd = { 1, 0x123456789abcdL, 5 }; struct B gb = { 1, 2, 3, 0x1234567, 0x55 };
int main(void) { Z(struct A, a) a.c = 1; a.a = 0x12345678; h("A", &a, sizeof a); Z(struct B, b) b.l = 1; b.a = 2; b.d = 3; b.e = 0x1234567; b.f = 0x55; h("B", &b, sizeof b); Z(struct C, c) c.a = 0x12345; c.b = 0x3456; h("C", &c, sizeof c); Z(struct D, d) d.s = 1; d.b = 0x123456789abcdL; d.k = 5; h("D", &d, sizeof d); Z(struct E, e) e.c = 1; e.a = 0x12345678; e.b = 77; h("E", &e, sizeof e);
 h("gA", &ga, sizeof ga); h("gB", &gb, sizeof gb); h("gC", &gc, sizeof gc); h("gD", &gd, sizeof gd); return 0; }
