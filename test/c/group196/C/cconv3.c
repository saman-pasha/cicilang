#if !defined(__x86_64__) || !defined(__ELF__)
int main(void) { return 0; }
#else
#include <stdio.h>
__attribute__((regcall)) int rc(int a, int b) { return a - b; }
extern int prc(void) __asm__("__regcall3__rc") __attribute__((weak));
extern int plain(void) __asm__("rc") __attribute__((weak));
int main(void) { int (*a)(void) = prc, (*b)(void) = plain; printf("%d %d %d\n", rc(5, 3), a != 0, b != 0); return 0; }
#endif
