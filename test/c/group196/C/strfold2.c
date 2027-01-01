#include <stdio.h>
int g = __builtin_strlen("xy"); unsigned long h = __builtin_strlen("a\0bcd") + 1;
int main(void) { static int s = __builtin_strcmp("a", "b"); printf("%d %lu %d %lu %d %d\n", g, h, s, __builtin_strlen("hello" + 2), __builtin_memcmp("a\0x", "a\0y", 3), __builtin_strncmp("abc", "abd", 2));
 char b[__builtin_strlen("four")]; printf("%zu %d\n", sizeof b, *("abc" + 1) == 'b'); return 0; }
