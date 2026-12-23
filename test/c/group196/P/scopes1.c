/* scopes of many names (1.6.196): a name of a long block found by its nearest declaration, an earlier one under a later block's, a
   typedef that an object hides and an object that a typedef hides, a parameter among sixty locals, a tag of a block */
#include <stdio.h>
#define L4(p) int p##0 = s++, p##1 = s++, p##2 = s++, p##3 = s++;
#define L16(p) L4(p##0) L4(p##1) L4(p##2) L4(p##3)
#define S4(p) (p##0 + p##1 + p##2 + p##3)
#define S16(p) (S4(p##0) + S4(p##1) + S4(p##2) + S4(p##3))
typedef int t0; typedef long t1; typedef char t2;
struct tag { char c[3]; };
int a00 = 7000; int far[] = { 1, 2, 3, 4, 5, 6 };
static int deep(int s, int last) {
  int r = 0;
  int first = 5;
  t0 t1 = 4;                                  /* an object hides the file's typedef */
  extern int far[];                           /* its bound is a later declaration's */
  L16(a) L16(b) L16(c) L16(f) L16(g)
  extern int far[6];
  r += S16(a) + S16(b) + S16(c) + S16(f) + S16(g) + first + last + (int)sizeof t1 + (int)sizeof far + far[5];
  {
    typedef short first_t; struct tag { char c[9]; } g; typedef double t0;
    first_t a00 = 100;                        /* ... an earlier name of the long block */
    L16(d)
    t0 x = 0.5; r += (int)(x * 4) + a00 + S16(d) + (int)sizeof(struct tag) + (int)sizeof g + b33;
    { L16(a) { long a33 = 1000; r += (int)a33 + (int)sizeof a33; } r += a00 + a33; { extern int a00; r += a00; } }
    r += a33 + a00;
  }
  { t0 y = 3; r += y + (int)sizeof(struct tag) + a00 + (int)sizeof(t2) + c33; }
  for (int a01 = 0; a01 < 2; a01++) { L4(e) r += a01 + e3; }
  return r + a01 + first;
}
int main(void) { printf("%d %d\n", deep(1, 2), deep(100, 3)); return 0; }
