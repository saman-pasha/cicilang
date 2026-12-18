/* CALLS THAT A LIBRARY HEADER'S MACROS WRITE, for the driver gate (1.6.167; lk_secure.h, the form of Apple's fortify
   headers; as C and as C++): each line's warning is clang's, at the file's line, with its note in the header */
#include <lk_secure.h>
char g[4];
void f(const char *s, int n) {
  char b[4];
  strcpy(b, "too long for it");
  memcpy(b, s, 8);
  memset(b, 0, 9);
  strncpy(b, s, 10);
  strcat(b, s);
  sprintf(b, "%d %s", n, "abcdef");
  snprintf(b, 10, "%d", n);
  strcpy(g, "abcdefgh");
  sprintf(b, "%d %d");
  memcpy(b, s, sizeof s);
}
