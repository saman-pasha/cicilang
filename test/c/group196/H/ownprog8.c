/* a tokenizer that fills an array the caller owns, and its errors */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
enum kind { NUM, ID, OP }; struct tok { enum kind k; own char *text; long num; };
struct toks { own struct tok *v; int n, cap; };
static struct tok *next(struct toks *t) tie t { if (t->n == t->cap) { int cap = t->cap ? 2 * t->cap : 4; own struct tok *v = realloc(t->v, (size_t)cap * sizeof *v); if (!v) return NULL; memset(v + t->n, 0, (size_t)(cap - t->n) * sizeof *v); t->v = v; t->cap = cap; } return &t->v[t->n++]; }
static int lex(const char *s, struct toks *out) { while (*s) { if (isspace((unsigned char)*s)) { s++; continue; } struct tok *t = next(out); if (!t) return -1; if (isdigit((unsigned char)*s)) { char *e; t->k = NUM; t->num = strtol(s, &e, 10); s = e; } else if (isalpha((unsigned char)*s)) { const char *b = s; while (isalnum((unsigned char)*s)) s++; t->k = ID; t->text = strndup(b, (size_t)(s - b)); if (!t->text) return -1; } else { t->k = OP; t->num = *s++; } } return 0; }
static void toks_free(struct toks *t) { for (int i = 0; i < t->n; i++) if (t->v[i].k == ID) free(t->v[i].text); free(t->v); t->v = NULL; t->n = t->cap = 0; }
int main(void) { struct toks t = {0}; int r = lex("foo = 12 + bar7*3", &t); if (r == 0) for (int i = 0; i < t.n; i++) { if (t.v[i].k == ID) printf("id %s\n", t.v[i].text); else if (t.v[i].k == NUM) printf("num %ld\n", t.v[i].num); else printf("op %c\n", (char)t.v[i].num); } toks_free(&t); return r != 0; }
