#include <stdio.h>
#define MSG "hello
#define APOS don't
#define OK 'x'
struct p { int a, b; };
static int add(int a, int b) { return a + b; }
int main(int argc, char **argv) {
  struct p q = { 1, 2 };
  if (argc > 1) {
    printf("usage: %s <file>\n, argv[0]);
    return 1;
  }
  puts(MSG);
  for (int i = 0; i < 3; i++)
    printf("%d\n", add(i, q.a));
  switch (argc) { case 1: puts('1'); break; default: break; }
  return OK == 'x' ? 0 : `date`;
}
int last = undeclared_last;
