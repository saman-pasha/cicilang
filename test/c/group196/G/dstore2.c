/* a library header asks malloc, whose -D names another -D's name: each build's declaration is its own (1.6.196) */
#include <stdlib.h>
#include <stdio.h>
#undef malloc
#undef mymalloc
#define P2(a) #a
#define P(a) P2(a)
static char pool[64];
void *NAME(size_t n) { printf("%s %d\n", P(NAME), (int)n); return pool; }
int main(void) { char *p = NAME(8); p[0] = 'x'; printf("%c\n", pool[0]); return 0; }
