/* objects of 2^60 bytes, whose sizes the evaluator holds as digits (1.6.214) */
#include <stdio.h>
extern char a[1ul << 60]; extern short b[1ul << 59]; extern char c[1024][1ul << 50];
unsigned long f(void) { return sizeof(a); }
int g(void) { return sizeof(a) > 0; }
unsigned long h(void) { return sizeof b + sizeof(char[1ul << 60]); }
int main(void) { printf("%lu %d %lu %lu\n", f(), g(), h(), (unsigned long)sizeof(c) / 3); return 0; }
