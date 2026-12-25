/* a value read out of heap memory is what the place holds: swaps, sorts and copies of elements in the function that owns them */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec1 { const char *v; int n; };
static void two_types(void) { { const char *t = "x"; puts(t); } own struct vec1 *t = calloc(1, sizeof *t); if (!t) return; { char w[4] = "mno"; t->v = w; puts(t->v); } free(t); }   // one name of two types
int main(void) {
  const char **v = calloc(4, sizeof *v); if (!v) return 1;
  v[0] = "d"; v[1] = "b"; v[2] = "a"; v[3] = "c";
  for (int i = 1; i < 4; i++) for (int j = i; j > 0 && strcmp(v[j - 1], v[j]) > 0; j--) { const char *t = v[j]; v[j] = v[j - 1]; v[j - 1] = t; }
  printf("%s %s %s %s\n", v[0], v[1], v[2], v[3]);
  char w[4] = "abc"; v[0] = w; const char *t = v[0]; v[0] = v[1]; v[1] = t; printf("%s %s\n", v[0], v[1]);
  v[2] = v[3] = "y"; printf("%s %s\n", v[2], v[3]); free(v);
  own struct sub *s = calloc(3, sizeof *s); if (!s) return 1;
  s[0].ud = "f"; s[1].ud = "e"; s[1].n = 7;
  const char *u = s[0].ud; s[0].ud = s[1].ud; s[1].ud = u;
  struct sub x = s[0]; s[0] = s[1]; s[1] = x; printf("%s %s %d %d\n", s[0].ud, s[1].ud, s[0].n, s[1].n);
  struct sub z = { "z", 1 }; s[2] = z; s[0] = s[2]; puts(s[0].ud); *s = (struct sub){ "q", 2 }; puts(s->ud);
  { char k[4] = "ijk"; s[1].ud = k; puts(s[1].ud); } struct sub y = s[1]; printf("%d\n", y.n);
  s[1] = s[0]; puts(s[1].ud); free(s);
  two_types(); return 0;
}
