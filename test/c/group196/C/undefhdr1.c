/* cicilang 1.6.214: a library header's static function declared again and used is defined, and one that the file alone declares is not */
#if __has_include(<byteswap.h>)
#include <byteswap.h>
static __inline __uint16_t __bswap_16(__uint16_t x);
int first(void) { return __bswap_16(0x0102); }
#endif
static int nowhere(int x);
int second(void) { return nowhere(1); }
int main(void) { return 0; }
