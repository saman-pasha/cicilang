/* builds under -D and -U over one store (1.6.196): each is its own, and a header of the C library is read under the names that it asks */
#include <stdio.h>
#include <stdlib.h>
#include <assert.h>
#include <errno.h>
#include "dstore1.h"
int main(void) {
#ifdef ZED
  printf("ZED %d\n", ZED);
#else
  int ZED = 3; printf("no %d\n", ZED);
#endif
#ifdef NDEBUG
  printf("ndebug\n");
#endif
  assert(owz() != 77 || errno);
#ifdef _GNU_SOURCE
  char *s = 0; int n = asprintf(&s, "%d", owz()); printf("%d %s\n", n, s); free(s);
#endif
#ifdef L_tmpnam
  printf("%d %d\n", (int)sizeof(off_t), BUFSIZ);
#endif
  char *p = malloc(4); if (!p) return 1; p[0] = 'x'; printf("%c\n", p[0]); free(p);
  return 0; }
