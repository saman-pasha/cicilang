// cicilang 1.6.156: a static function of the name of <byteswap.h>'s own, in a unit whose library headers hold none: no clash
#include <cstdint>
static unsigned __bswap_32(unsigned x) { return x * 7; }
unsigned from_b(unsigned x) { return __bswap_32(x); }
