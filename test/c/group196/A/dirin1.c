/* a #define and an #undef in the middle of an item, a statement, a list and an expression (1.6.218, pp_mid_item/1) */
#include <stdio.h>
struct s { int a; }
#define AFTER 1
sv, sw;
typedef struct {
  int x
#define X1 1
  , y;
#define X2 2
  int z;
} named
#undef X1
;
enum { E0,
#define E0 E0
  E1
#define E1 E1
};
static int f(int a,
#define P 4
             int b)
#define Q 5
{
  if (a) {
    b++;
  }
#define R 6
  else {
    b--;
  }
  if (a) b++;
#undef R
#define R 7
  else b--;
  do { a++; }
#define T 9
  while (a < T);
  do a--;
#define U 3
  while (a > U);
  return a +
#define V 11
    b * V;
}
int arr[] = { 1,
#define N1 2
  N1, 3
#define N2 4
  , N2 };
int
#define NM g1
NM = 5;
const char *str = "a"
#define S "b"
  S "c";
int main(void) {
  int r = f(1, 2), i;
  for (i = 0;
#define LIM 3
       i < LIM; i++) r += arr[i];
  printf("%d %d %d %d %s %zu %d\n", r, E1, g1, (int)sizeof arr, str, sizeof(named), sv.a
#define LAST
    LAST);
  switch (r) {
#define CS 4
  case CS: break;
  default:
#define DD 1
    r = DD;
  }
  return r + AFTER + X2 - 3;
}
