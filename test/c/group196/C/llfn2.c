#include <stdio.h>
#include <stddef.h>
#include <setjmp.h>
#define A(...) __attribute__((__VA_ARGS__))
A(no_builtin, noinline) static void fill(unsigned char *p, int c, size_t n) { while (n--) *p++ = (unsigned char)c; }
A(noinline) void *memset(void *p, int c, size_t n) { fill(p, c, n); return p; }
int main(void) { char b[100]; volatile int n = 100; memset(b, 3, n); int s = 0; for (int i = 0; i < 100; i++) s += b[i]; printf("%d\n", s); return 0; }
