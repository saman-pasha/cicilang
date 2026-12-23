#if !defined(__x86_64__) || !defined(__ELF__)
int main(void) { return 0; }
#else
#include <stdio.h>
extern long g(long a, long b, double c, long d, long e) __attribute__((ms_abi));
__asm__(".globl g\ng: mov %rcx, %rax\nadd %r9, %rax\nret");
__attribute__((ms_abi)) long f(long a, long b) { long r; __asm__("mov %%rcx, %0" : "=r"(r)); return b * 10; }
int main(void) { long r; printf("%ld\n", g(7, 8, 9, 10, 11));
  __asm__("sub $40,%%rsp\nmov $1,%%rcx\nmov $2,%%rdx\nmov $5,%%rdi\nmov $6,%%rsi\ncall f\nadd $40,%%rsp" : "=a"(r) : : "rcx","rdx","rdi","rsi","r8","r9","r10","r11","memory");
  printf("%ld\n", r); return 0; }
#endif
