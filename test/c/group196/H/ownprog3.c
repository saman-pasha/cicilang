/* a tree of tokens, children in a heap array */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct node { own char *name; own struct node *kids; int n; };
static void clear(struct node *t) { for (int i = 0; i < t->n; i++) clear(&t->kids[i]); free(t->kids); t->kids = NULL; free(t->name); t->name = NULL; t->n = 0; }
static struct node *add(struct node *t, const char *name) tie t { own struct node *k = realloc(t->kids, (size_t)(t->n + 1) * sizeof *k); if (!k) return NULL; t->kids = k; struct node *c = &t->kids[t->n]; c->name = strdup(name); c->kids = NULL; c->n = 0; t->n++; return c; }
static void show(const struct node *t, int d) { printf("%*s%s\n", d * 2, "", t->name); for (int i = 0; i < t->n; i++) show(&t->kids[i], d + 1); }
int main(void) { struct node root = { strdup("root"), NULL, 0 }; add(&root, "a"); add(&root, "b"); struct node *b = &root.kids[1]; add(b, "b1"); add(b, "b2"); show(&root, 0); clear(&root); return 0; }
