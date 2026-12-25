/* ... and one of a result that another function gives */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ent { own char *key; own struct ent *next; };
struct lru { own struct ent *head; };
static void ent_free(own struct ent *e) { while (e) { own struct ent *n = move(e->next); free(e->key); free(e); e = move(n); } }
static own struct ent *mk(const char *k) { own struct ent *e = calloc(1, sizeof *e); if (!e) return NULL; e->key = strdup(k); if (!e->key) { free(e); return NULL; } return move(e); }
static own struct ent *mk2(const char *k) { own struct ent *e = mk(k); if (!e) return NULL; e->next = mk("z"); return move(e); }
static own struct ent *any(const char *k, int c) { if (c) return mk2(k); own struct ent *e = mk(k); return move(e); }
int main(void) { own struct ent *e = any("a", 1); if (!e) return 1; e->next = mk("b"); ent_free(move(e)); return 0; }
