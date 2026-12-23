#include <stdio.h>
#ifdef __ELF__
static int impl(int x) { return x + 41; }
static int (*resolve(void))(int) { return impl; }
int f(int x) __attribute__((ifunc("resolve")));
int real(int x) { return x + 5; }
static int wr(int) __attribute__((weakref("real")));
static int wa(int) __attribute__((weakref, alias("real")));
static int wn(int) __attribute__((weakref("nosuchfn")));
static int wo __attribute__((weakref("nosuchob")));
[[gnu::weak]] int nodef(int);
int g(int x) { return x * 2; }
[[gnu::alias("g")]] int ga(int x);
#endif
#if defined(__x86_64__)
__attribute__((naked)) long nk(long x, long y) { __asm__("push %rbx\n\tmov %rdi,%rbx\n\tlea 7(%rbx,%rsi),%rax\n\tpop %rbx\n\tret"); }
__attribute__((naked)) long nk3(long x) { __asm__("lea 3(%%rdi),%%rax\n\tret" : : : "rbx", "r12"); }
#elif defined(__aarch64__)
__attribute__((naked)) long nk(long x, long y) { __asm__("add x0, x0, x1\n\tadd x0, x0, #7\n\tret"); }
__attribute__((naked)) long nk3(long x) { __asm__("add x0, x0, #3\n\tret" : : : "x19", "x20"); }
#endif
long nk2(long x, long y) __attribute__((naked));
#if defined(__x86_64__)
long nk2(long x, long y) { ; __asm__("lea 1(%rdi),%rax\n\tret"); }
#else
long nk2(long x, long y) { ; __asm__("add x0, x0, #1\n\tret"); }
#endif
int v1 __asm__("foo.bar$1") = 3; int v2 __asm__("a b") = 4;
int h(int) __asm__("vc@@8"); int h(int x) { return x; }
int k(int) __asm__("9k"); int k(int x) { return x + 9; }
int main(void) {
#ifdef __ELF__
    printf("%d %d %d %d %d %d %d\n", f(1), wr(1), wa(2), wn != 0, &wo != 0, nodef != 0, ga(4));
#endif
    long s = 0; for (int i = 0; i < 100000; i++) s += nk(i, 2) - nk2(i, 0) + nk3(i);
    printf("%ld %d %d %d %d\n", s, v1, v2, h(1), k(1)); return 0; }
