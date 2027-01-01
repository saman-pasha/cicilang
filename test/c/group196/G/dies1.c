// the debug entries of C's types, of the scopes and of a variable length array, held to clang's by test/dies.awk
#include "dies1.h"
struct Op; typedef unsigned long ul; typedef struct N { int a; struct N *next; unsigned b : 3, c : 5; union { int u; float f; }; char s[4][5]; } N;
enum E { A, B = 5, C = -1 };
typedef int (*FP)(int, const char *);
int glob = 3; static const volatile int sv = 2; ul arr[7]; _Thread_local int tl; _Atomic int at; volatile int *const vp = &glob;
struct outer {
  int first, *second;
  struct named { int z; } nm;
  struct { int p, q; } un;
  enum hue h : 3;
  int (*cb)(struct outer *, int);
  int flex[];
};
typedef struct { int x; int y; } pt;
typedef struct { int x; int y; } pt2;
typedef enum { ONE = 1, BIG = 0xffffffff } en;
typedef int row[4];
struct outer *op; struct Op *opq; hanon ha; inh_t it; pt p1; pt2 p2; en e1; row rr[3]; const pt cp = {1, 2};
_BitInt(37) bi; unsigned _BitInt(9) ub; float _Complex cf; long double ld; _Float16 h16; __int128 big; typedef float V4 __attribute__((vector_size(16))); V4 vv;
void (*nop)(void); int (*np)(); int (*va)(int, ...);
int *keep(int *restrict p) { return p; }
static int sfn(N *n, enum E e, FP fp) {
  static int count;
  count++;
  { int inner = e; { int deep = inner; n->a += deep; } }
  for (int i = 0; i < 3; i++) { ul k = i; n->b = k; }
  return n->a + count + (fp != 0) + sv;
}
int vlas(int n, int m, int g[n][m]) {
  int v[n][m], w[3][n];
  v[0][0] = w[0][0] = g[0][0];
  for (int i = 0, j = 1; i < n; i++, j++) v[i][0] = j;
  if (n > 9) goto out;
  v[0][0]++;
out:
  return v[0][0];
}
int count(int n, ...) { return n; }
int main(void) { N n = {0}; int g[1][1] = {{1}}; return sfn(&n, A, 0) + vlas(1, 1, g) + count(0) - 5; }
