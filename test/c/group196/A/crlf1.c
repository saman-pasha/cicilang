/* a text of Windows's line ends (1.6.218) */
#include <stdio.h>
#include "crlf1.h"
#define T(x) x \
 + 1
#if CRLF_H == 3 // x
int main(void) { /* a
 b */ printf("%d %d %d\n", T(2), __LINE__, CRLF_H); // x \
  not here
  const char *s = "a\
b"; puts(s);
  return 0;
}
#endif
