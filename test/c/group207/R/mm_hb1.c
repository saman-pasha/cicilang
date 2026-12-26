// 1.6.255: a bit-field's place and the alignment that it gives its record, as clang lays them
#include <stdio.h>
#include <string.h>
struct A { short a : 9; char : 0; char b : 4; } __attribute__((packed));
struct B { long long : 6; short f : 9; };
struct C { unsigned a : 22; unsigned short : 0; long b : 32; signed char c; unsigned d : 10; } __attribute__((packed));
union U { long : 5; char c; };
#pragma pack(4)
struct D { int a : 20; int b : 20; long long c : 50; char d; };
#pragma pack()
struct F { char a : 3 __attribute__((aligned(4))); int b : 5 __attribute__((packed)); short : 4 __attribute__((aligned(2))); int c : 30; };
struct G { unsigned f0 : 1; short f1 : 4; _Bool : 1; signed char f3 : 4; signed char f4 : 5; char last; } __attribute__((packed));
#define P(T, M) { struct T t; memset(&t, 0, sizeof t); M; unsigned char *p = (unsigned char *) &t; printf(#T " %d %d:", (int) sizeof t, (int) _Alignof(struct T)); for (int i = 0; i < (int) sizeof t; i++) printf(" %02x", p[i]); printf("\n"); }
int main(void) {
  P(A, (t.a = -3, t.b = 5)) P(B, t.f = 77) P(C, (t.a = 123456, t.b = -9, t.c = 7, t.d = 1000)) P(D, (t.a = -5, t.b = 99999, t.c = 123456789012345, t.d = 3)) P(F, (t.a = 2, t.b = -7, t.c = 12345678)) P(G, (t.f0 = 1, t.f1 = 5, t.f3 = -3, t.f4 = 9, t.last = 4))
  printf("%d %d\n", (int) sizeof(union U), (int) _Alignof(union U));
  struct C c = {1, -2, 3, 4}; c.a += 5; c.b *= 1000; c.d--; printf("%d %d %d %d\n", (int) c.a, (int) c.b, c.c, c.d); return 0; }
