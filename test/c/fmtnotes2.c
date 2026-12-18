/* the same over a library header's macros, Apple's <stdio.h> and <string.h> (1.6.170): sprintf's and strcpy's arguments */
#include <lk_macstring.h>
#include <lk_macstdio.h>
#define ID(x) x
#define NAME "abcdefgh"
#define SIZE(x) sizeof(x)
struct R { int a; };
void f(char *b, int i, struct R *r) {
  char b4[4];
  sprintf(b, "ab\0cdefgh");
  sprintf(b, "a\0" "b");
  sprintf(b, "%d", i, i);
  sprintf(b, "%d" "\n", i, i);
  sprintf(b, "%d", i, ID(i));
  sprintf(b, "abcdefgh" + 1);
  sprintf(b, "%s", ID(i));
  sprintf(b, ID("%y"), i);
  sprintf(b, "%y", i);
  sprintf(b4, "%d%d%d%d", i, i, i, i);
  sprintf(b4, ID("abcdef"));
  strcpy(b4, NAME);
  strcpy(b4, ID("abcdefgh"));
  strcpy(b4, "abcdefgh" + 1);
  memset(r, 0, SIZE(r));
  memcpy(r, r, ID(sizeof(r)));
  memset(r, 0, sizeof(struct R *));
}
