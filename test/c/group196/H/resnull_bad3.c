/* ... of a record given by value too */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ent { own char *key; own struct ent *next; };
struct lru { own struct ent *head; };
static void ent_free(own struct ent *e) { while (e) { own struct ent *n = move(e->next); free(e->key); free(e); e = move(n); } }
static own struct ent *mk(const char *k) { own struct ent *e = calloc(1, sizeof *e); if (!e) return NULL; e->key = strdup(k); if (!e->key) { free(e); return NULL; } return move(e); }
struct buf { own char *a; own char *b; };
static struct buf mkbuf(int c) { struct buf x = {0}; x.a = strdup("q"); if (c) { x.b = strdup("t"); return x; } return x; }
int main(void) { struct buf x = mkbuf(1); x.b = strdup("r"); if (x.a && x.b) printf("%s %s\n", x.a, x.b); free(x.a); free(x.b); return 0; }
