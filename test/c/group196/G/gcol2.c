/* `-g': the places of conditions, conversions, lists and returns, clang's (the line table's rows, llvm-dwarfdump --debug-line):
 * each branch of a condition at its operator, a cast at its parenthesis, a conversion that nothing spells at its operand's first
 * token, a list's stores at its brace, and the one `ret' of a function that returns from two places at its closing brace. */
#include <complex.h>
int g(int);
struct C { int a, b; };
static const struct C k = {1, 2};
static const int K = 5;
struct B { unsigned x : 32; int y : 5; };
int conds(int a, int b, int *p) {
  int m = 0;
  if (a) m = 1;
  if (!a) m = 2;
  if (g(a)) m = 3;
  if (a && p) m = 4;
  if (!a || !p) m = 5;
  if (a + 1) m = 6;
  if (*p) m = 7;
  if (p == (void *)0) return 40;
  if (m == a) m++;
  if (a == 3 && !(p == 0)) m--;
  if ((a && b) || p) m = 1;
  if (a && (b || !p)) m = 2;
  if (!(a && b)) m = 3;
  if (a > 1 && b < 2 && m) m = 9; else m = 10;
  while (!a) { a++; }
  do { a--; } while (!g(a));
  for (; !p; p++) m++;
  while (a > 1 && b < 2) a--;
  for (; a > 1 || !b; ) a--;
  m = !a;
  m = (a > b) + !a;
  return a + m;
}
double casts(int a, double d, char *q, long n) {
  double r = (double)a / d;
  r = (int)d;
  int i = (char)a + 1;
  long l = (long)a;
  i = (int)n;
  void *v = (void *)n;
  i += *(int *)q;
  i += d;
  r = a;
  *(void **)q = v;
  *(long *)q = l;
  return (int)r + i;
}
int folds(double _Complex z, struct B *b) {
  int r = k.b + K;
  double e = creal(z);
  r += (int)e;
  b->x = 3; b->y = 2;
  r += b->x;
  return r + g(b->y);
}
void leaves(int a) { if (a) return; g(a); }
void falls(int a) { g(a); }
int lists(int a, int *p) {
  int v[8] = { g(a), [3] = a + 1, 7 };
  struct C c = { .b = g(2) };
  c.a = a;
  p = p + a;
  return v[a] + c.b + *p;
}
