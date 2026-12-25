// a misspelled call of a function that glibc declares twice, the second time by a macro (1.6.214)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
int f(char *b) { sscanfx(b, "%d", b);
 return 0; }
int g(char *b) { strtollx(b, 0, 10);
 return 0; }
int h(char *b) { return vsscanfx(b); }
int i(char *b) { return strerror_rr(1, b, 2); }
int k(char *b) { return lseekk(1, 2, 3); }
int m(char *b) { return freadd(b, 2, 3, stdin); }
int n(char *b) { return putcharr(2); }
int o(char *b) { sscanff(b, "%d", b); fscanff(stdin, "%d", b); return 0; }
