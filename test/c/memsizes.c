#include <string.h>
struct R { int a, b; };
typedef struct R RT;
void f(const char *s, char *b, struct R *r, struct R *q, RT *t, int **pp, int *ip) {
  (void)memcmp(r, q, sizeof q);
  (void)memcmp(r, q, sizeof r);
  (void)memcmp(q, r, sizeof *q);
  memcpy(r, q,
         sizeof(struct R *));
  memcpy(t, r, sizeof t);
  memcpy(r, t, sizeof(t));
  memcpy(t, q,
         sizeof (RT *));
  memset(pp, 0, sizeof ip);
  memcpy(b, s, sizeof ip);
  memmove(r,
          q,
          sizeof
          q);
  __builtin_memcpy(r, q,
                   sizeof q);
  bzero(r, sizeof q);
  { unsigned long n; memset(b, 0, 4); n = sizeof(int); memset(r, 0,
                                                               sizeof r); (void)n; }
}
