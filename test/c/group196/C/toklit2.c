// 1.6.214: ... and C's statement expression of a record's members
#include <stdio.h>
struct tok { const char *b; int n; }; struct lex { const char *p; struct tok t; };
void next(struct lex *l) { const char *s = l->p; while (*l->p && *l->p != ' ') ++l->p; l->t = ({ struct tok t; t.n = (int)(l->p - s); t.b = s; t; }); while (*l->p == ' ') ++l->p; }
int main(void) { struct lex l = {"one two three", {0, 0}}; for (next(&l); l.t.n; next(&l)) printf("%.*s\n", l.t.n, l.t.b); }
