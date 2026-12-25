#include <strings.h>
#include <string.h>
#include <stdint.h>
enum E { A, B };
typedef void vt;
const char *fn = __func__;
const char *fn2 = __FUNCTION__;
char fa[] = __func__;
int sz = sizeof(__func__);
enum E voidtoenum(void *p, const void *q, int *r, uintptr_t u) { enum E e = (enum E)q; e = (enum E)r; e = (enum E)u; return (enum E)p; }
void derefvoid(void *p, const void *q, vt *r) {
  *p;
  (void)*p;
  &*p;
  *q;
  (void)*r;
  sizeof(*p);
  &*q;
}
void g(char *d) {
  bzero(d, 0);
  bzero(d, (0));
  __builtin_bzero(d, 0);
  memset(d, 1, 0);
}
