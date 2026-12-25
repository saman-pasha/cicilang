#include <stdlib.h>
void f(size_t n) { own char *d = malloc(4); char *q = realloc(d, n); if (!q) return; free(q); }
int main(void) { return 0; }
