/* `-g': the places of what a macro writes, clang's: a token of a macro's body at the macro's name in the file, an argument's
 * at its own place (the line table's rows, llvm-dwarfdump --debug-line). */
#include <stddef.h>
int g(int);
int put(const char *, ...);
#define MAX(a, b) ((a) > (b) ? (a) : (b))
#define SQ(x) ((x) * (x))
#define SET(x, v) do { x = g(v); } while (0)
#define LIMIT 40
#define ADD(name, n) name ## _of(n)
#define SAY(fmt, ...) put(fmt, __VA_ARGS__)
#define STR(x) #x
#define LONG(a, b) \
  g(a) + \
  g(b)
#define EMPTY
#define DEF(name) int name(int x) { return g(x) * 2; }
DEF(twice)
int one_of(int n) { return n + 1; }
struct P { int x, y; };
#define PX(p) (p)->x
int f(int a, int b, struct P *p) {
  int m = MAX(a, b) + g(a);
  SET(m, b); m += g(m) * MAX(g(a), 3);
  if (p == NULL) return LIMIT;
  m += MAX(SQ(a), SQ(b + 1));
  m = MAX(MAX(a, b), m) - LIMIT;
  m += ADD(one, a);
  SAY("%d %s\n", m, STR(a b));
  m += LONG(a,
            b + 2) + a;
  EMPTY m--;
#define SQ2(x) SQ(x)
  m += SQ2(a);
#undef LIMIT
#define LIMIT 50
  if (m > LIMIT) m = LIMIT - a;
#if 0
  m = "not read";
#define SQ(x) 7
#endif
  while (SQ(m) < LIMIT) { m += SQ(m); PX(p) = m; }
  for (int i = 0; i < MAX(a, 3); i++) m ^= PX(p) + i;
  switch (MAX(a, b)) { case LIMIT: m = 1; break; default: m = g(m); }
  return MAX(m, PX(p));
}
