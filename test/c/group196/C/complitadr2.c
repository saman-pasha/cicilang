/* cicilang 1.6.214: trees and tables of compound literals at file scope and in a block */
#include <stdio.h>
typedef struct N { int v; struct N *l, *r; const char *nm; } N;
static N *tree = &(N){ 1, &(N){ 2, 0, 0, "two" }, &(N){ 3, &(N){ 4 }, .nm = "three" }, "one" };
static const char *const *names = (const char *const[]){ "a", "bb", "ccc", NULL };
static struct { int n; const int *v; } tab[] = { { 2, (const int[]){1, 2} }, { 3, (const int[]){3, 4, 5} }, { 1, &(const int){6} } };
int (*fns[])(const char *, ...) = { printf };
int sum(const int *p, int n) { int s = 0; while (n--) s += *p++; return s; }
union U { int i; float f; } *up = &(union U){ .f = 1.5f };
int main(void) {
  int k = 3;
  int *loc = (int[]){k, k + 1, k * 2}; N n = *tree; N *m = &(N){ k, tree, .nm = names[1] };
  printf("%d %d %d %s %s %s\n", tree->l->v, tree->r->v, tree->r->l->v, tree->l->nm, tree->r->nm, tree->nm);
  for (int i = 0; i < 3; i++) printf("%d ", sum(tab[i].v, tab[i].n)); 
  printf("%s %s %d %g %d %s %d\n", names[2], n.nm, loc[2], up->f, m->l->v, m->nm, ((struct { int a, b; }){k, 7}).b);
  loc[1] = 9; printf("%d %zu\n", sum(loc, 3), sizeof (int[]){1, 2, 3});
  return 0;
}
