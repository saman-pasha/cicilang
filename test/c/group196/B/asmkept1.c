#include <cpuid.h>
#include <stdio.h>
static inline unsigned long long rd(void) { unsigned lo, hi; __asm__ __volatile__("rdtsc" : "=a"(lo), "=d"(hi)); return ((unsigned long long)hi << 32) | lo; }
static inline int bsr(unsigned x) { int r; asm("bsrl %1, %0" : "=r"(r) : "rm"(x) : "cc"); return r; }
static inline void cpy(void *d0, const void *s0, unsigned long n) { unsigned long d = (unsigned long)d0, s = (unsigned long)s0; asm volatile("rep movsb" : "+D"(d), "+S"(s), "+c"(n) : : "memory"); }
static int cas(int *p, int o, int n) { unsigned char z; asm("lock; cmpxchgl %3, %1; sete %0" : "=q"(z), "+m"(*p), "+a"(o) : "r"(n) : "memory", "cc"); return z; }
static int add(int a, int b) { asm("addl %[b], %[a]" : [a] "+r"(a) : [b] "ri"(b)); return a; }
static int flg(int a, int b) { int r; asm("cmpl %2, %1" : "=@ccl"(r) : "r"(a), "r"(b)); return r; }
static unsigned bs(unsigned x) { asm("bswap %k0" : "=r"(x) : "0"(x)); return x; }
int main(void) { unsigned a, b, c, d; __cpuid(0, a, b, c, d); int x = 5; char s[4] = "abc", t[4]; cpy(t, s, 4); printf("%d %d %s %d %d %d %d %x\n", rd() > 0, bsr(256), t, cas(&x, 5, 9), x, add(3, 4), flg(1, 2), bs(0x01020304)); double y = 4; asm("sqrtsd %1, %0" : "=x"(y) : "xm"(y)); printf("%g\n", y); return 0; }
