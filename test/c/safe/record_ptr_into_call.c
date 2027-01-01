/* a pointer that a local record keeps hands its local to a call, beside a borrow of that local's own field (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct buf { own char *data; int n; } buf;
static void grow(buf *b, const char *src) { char *n = strdup(src); free(b->data); b->data = n; }
struct ctx { buf *b; };
int main(void) { buf v = { strdup("ab"), 2 }; struct ctx c = { &v }; grow(c.b, c.b->data); puts(v.data); free(v.data); return 0; }
