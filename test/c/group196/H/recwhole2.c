/* a record stored whole over an element of a slot array frees what the old one held, a move out leaves nothing: each release counted */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int made, gone;
static own char *dup(const char *s) { made++; return strdup(s); }
static void rel(own char *p) { if (p) gone++; free(p); }
struct in { own(rel) char *a; int k; };
struct job { int pri; struct in i; own(rel) char *name; };
static struct job g; static struct job tab[2];
static struct job mk(const char *s) { struct job j = {1, {dup(s), 2}, dup(s)}; return move(j); }
static void local(void) {
  struct job a[2] = {{0}}; a[0] = mk("a"); a[0] = mk("b"); a[1] = move(a[0]); a[1] = move(a[0]); printf("%d %d\n", made, gone);
  a[0] = (struct job){3, {dup("c"), 1}, NULL}; a[0].i = (struct in){dup("d"), 2}; struct job t = mk("e"); a[1] = move(t); printf("%s %s %d %d\n", a[0].i.a, a[1].name, made, gone);
}
static void still(int i) { static struct job s[2]; s[i % 2] = mk("s"); s[0] = move(s[1]); }
struct st { struct job v[3]; int n; };
static void alias(void) { struct st s = {0}, *p = &s; p->v[1].name = dup("n"); p->v[1].name = NULL; p->v[0] = mk("o"); p->v[0] = move(p->v[1]); p->v[2].name = dup("q"); rel(p->v[2].name); own(rel) char *t = move(s.v[2].name); rel(t); printf("%d %d\n", made, gone); p->v[2].name = dup("r"); }
int main(void) {
  local(); printf("%d %d\n", made, gone); alias(); printf("%d %d\n", made, gone);
  g = mk("g"); g = mk("h"); tab[0] = move(g); tab[1] = move(tab[0]); tab[1] = mk("i"); printf("%s %d %d\n", tab[1].name, made, gone);
  g = (struct job){0}; tab[1] = (struct job){0}; printf("%d %d\n", made, gone);
  for (int i = 0; i < 4; i++) still(i); still(1); printf("%d %d\n", made, gone);
  return 0;
}
