/* a container of pointers to text: what it was given of static storage is no place that the next one is stored in */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static const char *greek[] = {"alpha", "beta"}; static char shared[8] = "sh";
struct bag { const char **a; int n; };
static void add(struct bag *b, const char *s) { b->a[b->n++] = s; }
static int all(void) { const char *arr[8]; struct bag b = { arr, 0 }; char local[8] = "loc"; char *h = strdup("heap"); const char *t = greek[0]; if (!h) return 1; add(&b, greek[1]); add(&b, shared); add(&b, t); add(&b, h); add(&b, local); for (int i = 0; i < b.n; i++) puts(b.a[i]); b.n = 0; b.a = NULL; free(h); return 0; }
int main(void) { return all(); }
