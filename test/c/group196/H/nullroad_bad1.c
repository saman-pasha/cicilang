/* a later pass, whose owner holds an object, is walked */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct kv { int k; own struct kv *next; }; struct sec { int n; own struct kv *kv; own struct sec *next; };
static void drop(own struct sec *l) { while (l) { while (l->kv) { own struct kv *n = move(l->kv->next); free(l->kv); l->kv = move(n); } own struct sec *n = move(l->next); free(l); l = move(n); } }
int main(int c, char **v) { own struct sec *l = NULL; for (int i = 0; i < 4; i++) { if (l) { l->kv = calloc(1, sizeof(struct kv)); } else { l = calloc(1, sizeof *l); if (!l) return 1; } } drop(move(l)); return 0; }
