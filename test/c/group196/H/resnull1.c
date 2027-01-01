/* the own fields that a function's result holds null: a store into one is no overwrite of a live owner */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ent { own char *key; own struct ent *next; };
struct lru { own struct ent *head; };
static void ent_free(own struct ent *e) { while (e) { own struct ent *n = move(e->next); free(e->key); free(e); e = move(n); } }
static own struct ent *mk(const char *k) { own struct ent *e = calloc(1, sizeof *e); if (!e) return NULL; e->key = strdup(k); if (!e->key) { free(e); return NULL; } return move(e); }
struct buf { own char *a; own char *b; };
static struct buf mkbuf(void) { struct buf x = {0}; x.a = strdup("q"); return x; }
static own struct ent *mk2(const char *k) { own struct ent *e = mk(k); if (e) e->next = mk("z"); return move(e); }
static int put(struct lru *l, const char *k) { own struct ent *e = mk(k); if (!e) return -1; e->next = move(l->head); l->head = move(e); return 0; }
int main(void) {
  struct lru l = {0}; put(&l, "a"); put(&l, "b"); for (const struct ent *e = l.head; e; e = e->next) printf("%s ", e->key); puts(""); ent_free(move(l.head));
  struct buf x = mkbuf(); x.b = strdup("r"); if (x.a && x.b) printf("%s %s\n", x.a, x.b); free(x.a); free(x.b);
  own struct ent *e = mk2("c"); if (!e) return 1; printf("%s %s\n", e->key, e->next ? e->next->key : "-"); ent_free(move(e));
  return 0;
}
