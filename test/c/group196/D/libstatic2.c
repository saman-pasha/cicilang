/* ... and what stays: a header's static function declared again, a name of an arm that -std=c17 does not take (1.6.196) */
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <byteswap.h>
static __inline __uint32_t __bswap_32(__uint32_t);
static inline uint32_t swp(uint32_t x) { return __bswap_32(x); }
static size_t strlcpy(char *d, const char *s, size_t n) { if (n) { strncpy(d, s, n - 1); d[n - 1] = 0; } return strlen(s) + 100; }
static char *index(const char *s, int c) { return (char *)s + c; }
int main(void) { char b[4]; int n = (int)strlcpy(b, "abc", 4); printf("%d %s %s %x\n", n, b, index("abc", 1), swp(1)); return 0; }
