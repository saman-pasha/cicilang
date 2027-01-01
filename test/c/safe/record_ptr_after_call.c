/* a borrow of an own field, read after a call that a local record's pointer handed its struct to (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct buf { own char *data; int n; } buf;
static void grow(buf *b, const char *src) { char *n = strdup(src); free(b->data); b->data = n; }
struct ctx { buf *b; };
int main(void) { buf v = { strdup("ab"), 2 }; struct ctx c = { &v }; const char *p = c.b->data; grow(c.b, "lit"); puts(p); free(v.data); return 0; }
