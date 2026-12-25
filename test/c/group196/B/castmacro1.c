#include <ctype.h>
#define TI(c) ((int) (c) + 1)
#define T2(c) TI((c))
int f(char *s, unsigned long u) { int k = TI(s) + T2(s); if (isalpha(s)) k++; while (isspace(s) && !isdigit(*s)) s++;
  return isupper(s) ? 1 : k; }
int g(char *s) { return isalnum(s) + isalpha(s + 1); }
void h(char *s) { isalpha(*s); isalpha(3); TI(*s); T2(4); toupper(*s); }
#define VP(x) ((void *) (x))
#define CP(x) (char *) (x)
void k(int i, short s) { void *p = VP(i); p = VP(s + 1) ; p = CP(i); char *q = CP(i + 2); p = (void *) i; p = VP(p) == VP(i) ? p : 0; }
