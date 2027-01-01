// what the declaration and label rules of 1.6.77 keep in C: a do's condition, a function declared with no prototype and
// defined with one, a prototype repeated alike, a register variable whose address nothing takes, labels of one name in two
// functions, a nested switch's own default, a block's extern with no initializer, a pointer to an array returned and an
// array of pointers to functions, constant case values of an enumerator, a character and a sum, an integer converted to a
// pointer by a cast and an array's element read as an integer
#include <stdio.h>
enum { K = 4 };
int f();
int f(int a) { return a + 1; }
int g(int, ...);
int g(int a, ...);
int g(int a, ...) { return a * 2; }
static int arr[2] = { 5, 6 };
static int (*pick(void))[2] { return &arr; }
static int one(void) { return 1; }
static int two(void) { return 2; }
static int sw(int x, int y) {
  switch (x) {
  case K: return 40;
  case 'b': return 98;
  case 1 + 1:
    switch (y) { case 0: return 20; default: return 21; }
  default: return 0;
  }
}
static int labels(int n) {
  int s = 0;
again:
  s += n;
  if (--n > 0) goto again;
  return s;
}
static int labels2(int n) {
again:
  if (n > 3) return n;
  n++;
  goto again;
}
int ext = 7;
int main(void) {
  register int r = 3;
  int x = 0;
  do { x++; } while (x < r);
  extern int ext;
  int (*fs[2])(void) = { one, two };
  int *p = (int *)(long)0;
  int e = arr[1];
  printf("%d %d %d %d\n", f(1), g(2), (*pick())[1], fs[0]() + fs[1]());
  printf("%d %d %d %d %d\n", sw(4, 0), sw('b', 0), sw(2, 0), sw(2, 1), sw(9, 0));
  printf("%d %d %d %d %d\n", labels(3), labels2(1), x, ext, e + (p == 0));
  return 0;
}
