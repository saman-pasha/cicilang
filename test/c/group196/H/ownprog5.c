/* an environment of name=value pairs, split in place and copied */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct kv { own char *k, *v; };
static int parse(const char *s, struct kv *out, int max) { int n = 0; while (*s && n < max) { const char *eq = strchr(s, '='); if (!eq) break; const char *end = strchr(eq, ';'); size_t kl = (size_t)(eq - s), vl = end ? (size_t)(end - eq - 1) : strlen(eq + 1); out[n].k = strndup(s, kl); out[n].v = strndup(eq + 1, vl); if (!out[n].k || !out[n].v) { free(out[n].k); free(out[n].v); break; } n++; if (!end) break; s = end + 1; } return n; }
int main(void) { own struct kv *t = calloc(8, sizeof *t); if (!t) return 1; int n = parse("PATH=/bin;HOME=/root;X=", t, 8); for (int i = 0; i < n; i++) printf("%s -> '%s'\n", t[i].k, t[i].v); for (int i = 0; i < n; i++) { free(t[i].k); free(t[i].v); } free(t); return 0; }
