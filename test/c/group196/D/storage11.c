/* a store into a global register variable, by the asm that reads it back (1.6.196) */
#include <stdio.h>
register unsigned long sp __asm__("rsp");
static int __attribute__((noinline)) moves(void) {
  unsigned long a = sp, b, c;
  sp = a - 256; __asm__ volatile("mov %%rsp, %0" : "=r"(b)); sp += 256; __asm__ volatile("mov %%rsp, %0" : "=r"(c));
  return (a - b == 256) * 10 + (a == c);
}
int main(void) { printf("%d\n", moves()); return 0; }
