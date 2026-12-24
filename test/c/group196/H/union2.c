#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct val { int k; union { own char *s; int n; } u; };
static void set(struct val *v, const char *s) { if (v->k == 1) free(v->u.s); v->u.s = strdup(s); v->k = 1; }
static void num(struct val *v, int n) { if (v->k == 1) free(v->u.s); v->u.n = n; v->k = 2; }
static void done(struct val *v) { switch (v->k) { case 1: free(v->u.s); break; default: break; } v->k = 0; }
static void show(const struct val *v) { if (v->k == 1) puts(v->u.s); else printf("%d\n", v->u.n); }
int main(void) { struct val v = {0}; num(&v, 4); show(&v); set(&v, "ab"); show(&v); set(&v, "cd"); show(&v); num(&v, 5); show(&v); done(&v); struct val t[3] = {0}; for (int i = 0; i < 3; i++) { if (i == 1) num(&t[i], i); else set(&t[i], "x"); } for (int i = 0; i < 3; i++) show(&t[i]); for (int i = 0; i < 3; i++) done(&t[i]); return 0; }
