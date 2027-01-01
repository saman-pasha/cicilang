// a file of slips over a list (1.6.196)
#include <stdio.h>
#include <stdlib.h>
struct item { int id; char name[16]; struct item *next; };
typedef int (*cb_t)(struct item *, int);
static int visit(struct item *it, int n) { return it->id + n; }
static struct item *mk(int id) {
  struct item *p = malloc(sizeof(struct item));
  p.id = id;
  p->name = "abc";
  p->next = NULL;
  return *p;
}
static int run(cb_t cb, struct item *it) { return cb(it); }
static void show(struct item it) { printf("%s %d\n", it.id, it.name); }
int total(struct item *l) {
  int s = 0;
  for (struct item *p = l; p; p = p.next) s += p;
  while (l != 0) { l = l->nxt; }
  return s
}
int main(int argc, char **argv) {
  struct item a = { 1, "x", 0 };
  run(visit, a);
  run(visit);
  show(&a);
  cb_t f = show;
  f(&a, "2");
  mk(1)->id = 2;
  argv = argc;
  return total(&a) + mk;
}
