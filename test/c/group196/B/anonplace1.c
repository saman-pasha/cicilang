#include <stdio.h>
#include <stdarg.h>
struct lex { const char *s; int line; struct { int k; long num; } tok; struct { int z; } arr[2], *pt; };
void a1(struct lex *l) { l->tok = 3; }
void a2(struct lex *l) { l->arr[0] = 3; }
void a3(struct lex *l) { l->tok = l->arr[1]; }
void a4(struct lex *l) { int k = l->tok; k = l->tok; l->pt = &l->tok; l->pt = 3; }
void a5(struct lex *l) { printf("%s\n", l->tok); printf("%d\n", l->arr[0]); printf("%p\n", l->pt); }
int a6(struct lex *l) { if (l->tok) return 1; return l->tok + 1; }
void a7(struct lex l) { struct { int q; } loc; loc = 3; loc = l.tok; printf("%d", loc); }
void b1(void) { printf("%.*s %*d\n", 3L, "abc", "4", 5); }
struct l2 { struct { int kk; union { long nn; char cc; }; } t2; }; void c1(struct l2 *l) { l->t2 = 3; }
