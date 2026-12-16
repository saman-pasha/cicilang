// A static function of a library header declared again with no body, which keeps the header's definition (1.6.157)
#include <byteswap.h>
#include <cstdio>
static __inline __uint16_t __bswap_16(__uint16_t x);
int main() { printf("%x\n", __bswap_16(0x0102)); return 0; }
