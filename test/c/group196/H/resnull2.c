/* a cache of entries: a call gives an entry whose link is null, and the list takes it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ent { own char *key; own char *val; struct ent *prev; own struct ent *next; };
struct lru { own struct ent *head; struct ent *tail; int n, cap; };
static own struct ent *ent_new(const char *k, const char *v) { own struct ent *e = calloc(1, sizeof *e); if (!e) return NULL; e->key = strdup(k); e->val = strdup(v); if (!e->key || !e->val) { free(e->key); free(e->val); free(e); return NULL; } return move(e); }
static void ent_free(own struct ent *e) { if (e) { free(e->key); free(e->val); ent_free(move(e->next)); free(e); } }
static int put(struct lru *l, const char *k, const char *v) { own struct ent *e = ent_new(k, v); if (!e) return -1; e->next = move(l->head); l->head = move(e); return ++l->n; }
static const char *get(struct lru *l, const char *k) tie l { for (struct ent *e = l->head; e; e = e->next) if (!strcmp(e->key, k)) return e->val; return NULL; }
int main(void) { struct lru l = {0}; put(&l, "a", "1"); put(&l, "b", "2"); put(&l, "a", "3"); const char *s = get(&l, "a"); printf("%s %d %d\n", s ? s : "-", l.n, get(&l, "z") == NULL); ent_free(move(l.head)); return 0; }
