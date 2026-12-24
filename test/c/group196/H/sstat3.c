#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct buf { own char *data; int n; };
static struct buf *get(void) { static struct buf b; return &b; }
static void set(struct buf *b, const char *s) { free(b->data); b->data = strdup(s); b->n++; }
int main(void) { set(get(), "a"); set(get(), "b"); puts(get()->data); printf("%d\n", get()->n); return 0; }
