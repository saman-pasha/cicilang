/* a queue whose tail is tied to its head: an own field behind the tied member is an own slot */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct msg { own char *body; own struct msg *next; };
struct q { own struct msg *head; struct msg *tail tie head; int n; };
static void push(struct q *q, const char *b) {
  own struct msg *m = calloc(1, sizeof *m);
  if (!m) return;
  m->body = strdup(b);
  if (!q->head) { q->head = move(m); q->tail = q->head; } else { q->tail->next = move(m); q->tail = q->tail->next; }
  q->n++;
}
static void drain(struct q *q) {
  while (q->head) { own struct msg *m = move(q->head); q->head = move(m->next); puts(m->body); free(m->body); free(m); q->n--; }
  q->tail = NULL;
}
int main(void) { struct q q = {0}; push(&q, "a"); push(&q, "b"); push(&q, "c"); if (q.tail) puts(q.tail->body); drain(&q); push(&q, "d"); drain(&q); return q.n; }
