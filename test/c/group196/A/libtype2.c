// (1.6.218) ... in blocks, in a definition, by an object and a typedef, and static
#include <stdlib.h>
#include <stdio.h>
int main(void) {
  int getenv(int);
  int abs(char *);
  extern int atol(char *);
  int printf(char *, ...);
  return 0;
}
int atoi(char *s) { return 0; }
int lb(void) { char *strlen(int); return 0; }
int rand;
typedef int srand;
static int random(void) { return 0; }
