/* the own fields of a local array's elements are own slots: freed, stored, moved, by an index of any value, a pointer that walks them, a goto */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
struct S { int k; struct V v[2]; own char *name; };
static int two(void) { struct V t[2] = {0};
  t[0].data = strdup("ab"); t[1].data = strdup("cd"); puts(t[0].data); puts(t[1].data);
  free(t[0].data); free(t[1].data); return 0; }
static int loop(int n) { struct V t[12]; for (int i = 0; i < n; i++) { t[i].data = strdup("x"); t[i].n = i; } int s = 0; for (int i = 0; i < n; i++) { s += t[i].n + t[i].data[0]; free(t[i].data); } return s; }
static int inner(void) { struct S s = {0}; s.name = strdup("nm"); s.v[0].data = strdup("a"); s.v[1].data = strdup("b"); printf("%s %s %s\n", s.name, s.v[0].data, s.v[1].data); free(s.v[0].data); free(s.v[1].data); free(s.name); return s.k; }
static int again(void) { struct V t[2]; t[0].data = strdup("ab"); t[0].data = strdup("cd"); puts(t[0].data); t->data = strdup("ef"); puts((t + 0)->data); own char *m = move(t[0].data); puts(m); free(m); return 0; }
static int walk1(void) { struct V t[2] = {0}; t[0].data = strdup("ab"); for (struct V *p = t; p < t + 2; p++) free(p->data); return 0; }
static int f(int c) { int r = 1; struct V t[2]; t[0].data = strdup("ab"); t[1].data = strdup("cd"); if (c == 1) goto out; puts(t[0].data); r = 0; out: free(t[0].data); free(t[1].data); return r; }
static int g(int c) { int r = 1; if (c == 1) goto out; { struct V t[2]; t[0].data = strdup("ab"); puts(t[0].data); free(t[0].data); r = 0; } out: return r; }
static int back(void) { int k = 0; again: { struct V t[2]; t[k].data = strdup("ab"); puts(t[k].data); free(t[k].data); if (++k < 2) goto again; } return k; }
static int sw(int c) { switch (c) { case 0: { struct V t[2]; t[c].data = strdup("sw"); puts(t[0].data); free(t[c].data); break; } default: puts("d"); } return c; }
int main(void) { two(); walk1(); printf("%d%d%d%d\n", f(0), f(1), g(0), g(1)); printf("%d\n", back()); sw(0); sw(1); printf("%d\n", loop(12)); printf("%d\n", inner()); printf("%d\n", again()); return 0; }
