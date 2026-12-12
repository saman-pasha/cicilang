/* regcomp fills the caller's record with a compiled pattern, which regfree frees (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <regex.h>
int main(void) { regex_t re; if (regcomp(&re, "a+", REG_EXTENDED) != 0) return 1; int m = regexec(&re, "caab", 0, NULL, 0); printf("%d\n", m == 0); return 0; }
