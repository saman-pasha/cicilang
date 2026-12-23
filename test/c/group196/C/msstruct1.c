#define M __attribute__((ms_struct))
struct M A { char a : 3; int b : 5; short c : 2; };
struct M B { char a : 3; char b : 5; char c : 2; };
struct M C { char a; int b : 5; int : 0; char c; };
struct M D { char a : 3; int : 0; char b; };
struct M E { int a : 3; int b : 30; char c; };
struct M F { char a : 3; short b; };
struct M G { long long a : 3; char b; };
struct M H { char a; long long b; };
struct __attribute__((ms_struct, packed)) I { char a : 3; int b : 5; };
struct M J { int : 0; char a; int : 0; char b; };
union M K { char a : 3; int b : 5; };
struct M N { short a : 9; short b : 9; int c : 1; };
struct M O { int a : 1; unsigned b : 2; enum { X } c : 3; _Bool d : 1; char e : 1; };
#pragma ms_struct on
struct PP { char a : 3; int b : 5; }; struct Q { struct PP p; char c : 2; int d : 2; };
#pragma ms_struct off
struct R { char a : 3; int b : 5; };
#pragma ms_struct on
struct S { char a : 3; int b : 5; } __attribute__((gcc_struct));
#pragma ms_struct reset
struct T { char a : 3; int b : 5; }; struct __attribute__((packed)) M U { char a : 3; int b : 5; char c; };
#pragma pack(1)
struct M V { char a; int b : 5; char c; int d; };
#undef M
#include <stdio.h>
#define SH(T) { union { struct T s; unsigned char b[64]; } u; for (int i = 0; i < 64; i++) u.b[i] = 0; printf(#T " %zu %zu", sizeof(struct T), _Alignof(struct T)); 
#define EN for (int i = 0; i < (int)sizeof u.s; i++) printf(" %02x", u.b[i]); printf("\n"); }
int main(void) { SH(A) u.s.a = -1; u.s.b = 3; u.s.c = 1; EN SH(B) u.s.a = 1; u.s.b = 3; u.s.c = 1; EN SH(C) u.s.a = 1; u.s.b = 3; u.s.c = 1; EN SH(D) u.s.a = 1; u.s.b = 3; EN SH(E) u.s.a = 1; u.s.b = 3; u.s.c = 1; EN SH(F) u.s.a = 1; u.s.b = 3; EN
 SH(G) u.s.a = 1; u.s.b = 3; EN SH(H) u.s.a = 1; u.s.b = 3; EN SH(I) u.s.a = 1; u.s.b = 3; EN SH(J) u.s.a = 1; u.s.b = 3; EN SH(N) u.s.a = 1; u.s.b = 3; u.s.c = 1; EN SH(O) u.s.a = 1; u.s.b = 3; u.s.c = 1; u.s.d = 1; u.s.e = 1; EN
 SH(PP) u.s.a = 1; u.s.b = 3; EN SH(Q) u.s.p.a = 1; u.s.c = 1; u.s.d = 1; EN SH(R) u.s.a = 1; u.s.b = 3; EN SH(S) u.s.a = 1; u.s.b = 3; EN SH(T) u.s.a = 1; u.s.b = 3; EN SH(U) u.s.a = 1; u.s.b = 3; u.s.c = 1; EN SH(V) u.s.a = 1; u.s.b = 3; u.s.c = 1; u.s.d = 5; EN printf("%zu %zu %zu\n", sizeof(union K), _Alignof(union K), sizeof(struct { char c; union K k; })); return 0; }
