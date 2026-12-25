/* a string builder and a splitter */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sb { own char *s; size_t n, cap; };
static int sb_put(struct sb *b, const char *t) { size_t k = strlen(t); if (b->n + k + 1 > b->cap) { size_t cap = (b->n + k + 1) * 2; own char *s = realloc(b->s, cap); if (!s) return -1; b->s = s; b->cap = cap; } memcpy(b->s + b->n, t, k + 1); b->n += k; return 0; }
static own char *sb_take(struct sb *b) { own char *s = move(b->s); b->s = NULL; b->n = b->cap = 0; return s; }
static own char *join(const char *const *v, int n, const char *sep) { struct sb b = {0}; for (int i = 0; i < n; i++) { if ((i && sb_put(&b, sep) < 0) || sb_put(&b, v[i]) < 0) { free(b.s); return NULL; } } return sb_take(&b); }
int main(void) { const char *v[] = { "a", "bc", "def" }; own char *s = join(v, 3, ", "); if (!s) return 1; puts(s); char *save = NULL; for (char *t = strtok_r(s, ", ", &save); t; t = strtok_r(NULL, ", ", &save)) puts(t); free(s); return 0; }
