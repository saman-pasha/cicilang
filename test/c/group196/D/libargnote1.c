// a library function's parameter in a warning's note (1.6.196)
#include <string.h>
#include <stdlib.h>
void take(char *d, const unsigned char *u);
void p1(const char *t, unsigned char *u, int *q) {
  strcpy(t, "x");
  memcpy(t, u, 2);
  strlen(u);
  puts2(t);
  take(t, q);
  free(t);
  strcat(u, t);
  size_t n = strlen(q);
}
