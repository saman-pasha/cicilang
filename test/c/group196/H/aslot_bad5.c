/* the slot's borrow in a call that may replace it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static void set(struct V *v, const char *s) { free(v->data); v->data = strdup(s); v->n++; }
int main(void) { struct V t[2] = {0}; set(&t[0], "ab"); set(&t[0], t[0].data); puts(t[0].data); return 0; }
