/* ... one that a road of the function fills is live */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ent { own char *key; own struct ent *next; };
struct lru { own struct ent *head; };
static void ent_free(own struct ent *e) { while (e) { own struct ent *n = move(e->next); free(e->key); free(e); e = move(n); } }
static own struct ent *mk(const char *k) { own struct ent *e = calloc(1, sizeof *e); if (!e) return NULL; e->key = strdup(k); if (!e->key) { free(e); return NULL; } return move(e); }
static own struct ent *mk3(const char *k, int n) { own struct ent *e = mk(k); if (!e) return NULL; if (n) e->next = mk("z"); return move(e); }
int main(void) { own struct ent *e = mk3("a", 1); if (!e) return 1; e->next = mk("b"); ent_free(move(e)); return 0; }
