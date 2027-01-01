// THE WORDS OF WHAT A MACRO OF THE PROGRAM WRITES, IN C++, for the driver gate (1.6.167; ../c/macrowords.h): a literal that
// rounds to zero, an unknown escape, a number that only an unsigned type holds, a multi-character constant, a logical not on
// a comparison's left, sizeof over sizeof of a pointer and a dangling else, and a literal that a macro is given -- each as
// clang++ says it, with the note `expanded from macro'
#include "../c/macrowords.h"
#define TINY 1e-400
#define ESC "\q"
#define BIGN 9223372036854775808
#define NOT(a, b) (!a == b)
#define DIV(p) (sizeof(p) / sizeof(*p))
#define ELSE(a, b) if (a) if (b) x = 1; else x = 2
#define MC 'ab'
#define LOG(s) puts(s)
extern "C" int puts(const char *);
double d = TINY;
const char *e = ESC;
unsigned long long u = BIGN;
double z = HTINY;
int f(int a, int b, int *p) {
  int x = 0;
  int r = NOT(a, b);
  r += DIV(p);
  ELSE(a, b);
  LOG("a\qb");
  return r + x + MC + HNOT(x, b) + HDIV(p);
}
