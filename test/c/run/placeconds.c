/* place calls over a conditional: arms that hold no memory that the check follows -- a null local, a global array, a string
   literal -- give a plain result, and an arm of new memory that a local owns a borrow of it, as clang builds them (1.6.98) */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static char g[] = "xyz";
static char h[] = "abc";
int main(int argc, char **argv) {
  char *q = 0;
  q = strchr(q ? q : g, 'y');
  printf("%s\n", q ? q : "none");
  q = strrchr(argc > 5 ? h : g, 'x');
  printf("%s\n", q ? q : "none");
  q = memchr(argc > 5 ? g : h, 'b', 3);
  printf("%c\n", q ? *q : '-');
  char *r = strstr(q ? q : g, "c");
  printf("%s\n", r ? r : "none");
  const char *s = strpbrk(argc > 0 ? "hello" : "world", "lr");
  printf("%s\n", s ? s : "none");
  char *m = malloc(4);
  if (!m) return 1;
  strcpy(m, "pqr");
  char *t = strchr(argc > 5 ? g : m, 'q');
  printf("%s\n", t ? t : "none");
  free(m);
  return 0;
}
