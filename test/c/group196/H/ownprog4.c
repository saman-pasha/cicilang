/* a queue of jobs in a ring */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { own char *cmd; int prio; };
struct ring { own struct job *q; unsigned head, n, cap; };
static int push(struct ring *r, const char *cmd, int prio) { if (r->n == r->cap) return 0; struct job *j = &r->q[(r->head + r->n) % r->cap]; j->cmd = strdup(cmd); j->prio = prio; r->n++; return 1; }
static struct job pop(struct ring *r) { unsigned h = r->head; r->head = (h + 1) % r->cap; r->n--; return move(r->q[h]); }
static void run(struct job j) { printf("%s %d\n", j.cmd, j.prio); free(j.cmd); }
int main(void) { struct ring r = { calloc(3, sizeof(struct job)), 0, 0, 3 }; if (!r.q) return 1; push(&r, "a", 1); push(&r, "b", 2); run(pop(&r)); push(&r, "c", 3); push(&r, "d", 4); if (!push(&r, "e", 5)) puts("full"); while (r.n) { struct job j = pop(&r); printf("%s %d\n", j.cmd, j.prio); free(j.cmd); } free(r.q); return 0; }
