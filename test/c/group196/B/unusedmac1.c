// a value thrown away beside a macro whose argument or body holds the same token (1.6.214)
#include <ctype.h>
#include <stdio.h>
void f(const char *s) { while (isspace((unsigned char) *s)) *s++; }
void g(const char *s) { while (*s) *s++; }
int h(int *p, int n) { while (toupper(n) == 3) n + 1; if (isdigit(*p)) *p; return isalpha(n) ? 1 : 2; }
struct s { int x; };
int i(struct s *q, int *p) { if (isdigit(q->x)) q->x; else !*p; isalpha(!*p); isdigit(q->x); return 0; }
int j(int *p) { isdigit(*p), 1; for (; isupper(*p);) *p; return 0; }
