/* cicilang 1.6.156: the C library's static functions called, one declared again with no body, and the program's own
   static function beside them: what the rule of a library header's static function defined again keeps */
#include <stdio.h>
#include <stdint.h>
#include <byteswap.h>
static __inline __uint16_t __bswap_16(__uint16_t x);
static unsigned swap_half(unsigned x) { return (x >> 16) | (x << 16); }
int main(void) {
  printf("%x %x %x\n", (unsigned)__bswap_32(0x01020304u), (unsigned)__bswap_16(0x0102), swap_half(0x00010002u));
  return 0;
}
