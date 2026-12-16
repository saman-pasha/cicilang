#include <stdint.h>
#include <byteswap.h>
static __inline __uint32_t __bswap_32(__uint32_t x) { return x; }
int main(void) { return (int)__bswap_32(5); }
