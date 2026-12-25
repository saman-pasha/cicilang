#include <stdlib.h>
typedef struct buf { own char *data; size_t len, cap; } buf;
void f(buf *b, size_t n) { char *q = realloc(b->data, n); if (!q) { b->data = NULL; return; } b->data = q; }
int main(void) { return 0; }
