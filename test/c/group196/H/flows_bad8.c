/* a literal's item, read after its free */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct tok { const char *s; int n; }; static void fill(struct tok *t, const char *s, int n) { *t = (struct tok){ s, n }; }
int main(void) { struct tok t; char *m = malloc(4); if (!m) return 1; strcpy(m, "ab"); fill(&t, m, 2); free(m); printf("%s\n", t.s); return 0; }
