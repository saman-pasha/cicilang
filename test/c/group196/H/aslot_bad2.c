#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static void set(struct V *v, const char *s) { free(v->data); v->data = strdup(s); v->n++; }
int main(void) { struct V t[2] = {0}; set(&t[0], "ab"); char *p = t[0].data; puts(p); set(&t[0], "cd"); puts(p); return 0; }
