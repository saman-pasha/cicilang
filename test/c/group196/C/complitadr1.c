/* cicilang 1.6.214: addresses into a compound literal at file scope */
#include <stdio.h>
struct P { char a; int b[3]; struct P *next; };
int *np = &((int[]){1, 2, 3})[1];
int *nq = ((int[]){4, 5, 6}) + 2;
int *nr = (int[]){7, 8, 9} + 1;
int *ns = &(struct P){1, {2, 3, 4}}.b[2];
int *nt = (struct P){1, {12, 13, 14}}.b;
char *nu = &(char[]){"hello"}[2];
char *nv = (char[]){"world"} + 1;
char *nw = &(struct P){'x'}.a;
struct P chain = { 'c', {1}, &(struct P){ 'd', {2}, (struct P[]){ {'e', {3}}, {'f', {4}} } + 1 } };
void *vp = (int[]){20, 21};
const int *cp = (const int[2]){30};
long d = (long)0;
int main(void) {
  static int once = 0; once++;
  printf("%d %d %d %d %d %s %s %c %c %c %d %d %d\n", *np, *nq, *nr, *ns, *nt, nu, nv, *nw, chain.next->a, chain.next->next->a, chain.next->next->b[0], *(int *)vp, cp[0] + cp[1]);
  return 0;
}
