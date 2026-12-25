/* two pointers compared: a void pointer ordered beside another, a function's beside an object's, two functions' ordered (1.6.214; C17 6.5.8/2) */
#include <stddef.h>
struct I; union U { int a; };
int c1(char *p, void *v, const void *cv, const char *cp, struct I *i, struct I *i2, int (*arr)[3], int *a, unsigned *u, int **pp, void (*f)(void), volatile void *vv) { int r = 0;
  r += p < v;
  r += v > p;
  r += p < NULL;
  r += p == NULL;
  r += v < NULL;
  r += cv < v;
  r += cp < v;
  r += i < i2;
  r += i < v;
  r += a < u;
  r += a == v;
  r += cv >= cp;
  r += (void *)p < v;
  r += p < (char *)v;
  r += *arr < v;
  r += pp <= v;
  r += f < NULL;
  r += f == NULL;
  r += vv < v;
  r += "a" < v;
  r += arr < a;
  r += &r < v;
  if (p >= v) return 1; while (v != p) p++;
  return r; }
int gg(void) { extern void *sbrk_(long); extern char *h; return h < sbrk_(0); }
int cmp5(int *a, void (*f)(void), void *v, int (*g)(int), void (*f2)(void)) { int r = 0;
  r += f == a;
  r += a == f;
  r += f == v;
  r += v == f;
  r += f == g;
  r += f < g;
  r += f < f2;
  r += f != 0;
  r += f > a;
  r += v < f;
  r += v < a;
  r += f <= v;
  r += f >= 0;
  r += cmp5 < g;
  return r; }
