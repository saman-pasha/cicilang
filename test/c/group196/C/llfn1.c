#include <stdio.h>
#include <setjmp.h>
#include <stddef.h>
#define A(...) __attribute__((__VA_ARGS__))
A(no_builtin, noinline) void *my_memset(void *p, int c, size_t n) { unsigned char *q = p; while (n--) *q++ = c; return p; }
A(no_builtin("memset", "memcpy"), noinline) void zero(char *p) { for (int i = 0; i < 64; i++) p[i] = 0; }
[[gnu::noinline]] int n1(int x) { return x + 1; } A(__noinline__) static int n2(int x) { return x + 2; } static inline A(always_inline) int n3(int x) { return x + 3; }
A(cold) A(noinline) int n4(int x) { return x + 4; } A(optnone) int n5(int x) { return x + 5; } A(optnone, minsize, cold) int n5b(int x) { return x + 5; } A(noinline) A(always_inline) int n6(int x) { return x + 6; }
A(noinline) int n7(int x); int n7(int x) { return x + 7; }
extern jmp_buf jb; int mysetjmp(jmp_buf) A(returns_twice);
int cm1, cm2[4]; A(patchable_function_entry(2)) int pf(int x) { return x; } A(zero_call_used_regs("all")) int zr(int x) { return x; }
int um A(model("large")); struct { int a; } sm A(model("small"));
int main(void) { char b[64]; my_memset(b, 7, 64); int s = 0; for (int i = 0; i < 64; i++) s += b[i]; zero(b); printf("%d %d %d\n", s, b[0], b[63]);
  printf("%d %d %d %d %d %d %d %d\n", n1(1), n2(1), n3(1), n4(1), n5(1), n5b(1), n6(1), n7(1)); printf("%d %d %d %d %d %d\n", cm1, cm2[3], pf(3), zr(4), um, sm.a);
  switch (s) { case 1: A(unused) lab: return 3; default: break; } return 0; }
