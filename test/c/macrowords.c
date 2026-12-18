/* THE WORDS OF WHAT A MACRO OF THE PROGRAM WRITES, for the driver gate (1.6.167; macrowords.h, lk_defs.h): a literal that
   rounds to zero, an unknown escape, a multi-character constant, a number that only an unsigned type holds, a logical not on
   a comparison's left, sizeof over sizeof of a pointer, a deprecated function through a function-like macro, a specifier
   written twice, `packed' that packs nothing and a dangling else -- each at the line that uses the macro, with clang's note
   `expanded from macro' at the #define's line, a macro's in a macro's body outer first, a header's macro in its header; a
   literal that a macro is given, with the macro's note; a value that a header's macro writes; a format's word through a
   macro that a deprecated name's statement names too; and the same forms where a LIBRARY header's macro writes them, which
   clang says at the file's line too; a body of a plain zero says nothing */
#include "macrowords.h"
#include <lk_defs.h>
int printf(const char *, ...);
#define TINY 1e-400
#define BIGC 'abcd'
#define ESC "\q"
#define BIGN 9223372036854775808
#define NOT(a, b) (!a == b)
#define DIV(p) (sizeof(p) / sizeof(*p))
#define OLD(x) old(x)
#define OLDV oldv
#define TWICE const const int
#define PK __attribute__((packed))
#define ELSE(a, b) if (a) if (b) x = 1; else x = 2
#define STR2(a) "x\w" a "\j"
#define MC 'ab'
#define MC5 'abcde'
#define U8 u8"\z"
#define PAIR(a, b) { a, "\k", b }
#define NEST ESC2
#define ESC2 "\y"
#define CONT "one" \
             "\m"
#define UNUSED "\v\g"
#define BIG2 (18446744073709551615 + HBIG)
#define CONSTQ const
#define PRINTV(x) printf("%s\n", x)
#define MINE LK_LIMIT
__attribute__((deprecated)) int old(int);
__attribute__((deprecated)) extern int oldv;
double d = TINY;
int c = BIGC;
const char *e = ESC;
unsigned long long u = BIGN;
const char *a2 = STR2("m") STR2("\p");
int b2 = MC + MC5;
const char *u8s = U8;
const char *t[] = PAIR("1", "2");
const char *n = NEST;
const char *ct = CONT;
unsigned long long g = BIG2;
const CONSTQ int q1 = 0;
CONSTQ const int q2 = 0;
HTWICE int q3 = 0;
double z = HTINY + HTINY;
unsigned char c1 = LK_LIMIT;
unsigned char c2 = MINE;
unsigned char c3 = HVAL;
unsigned char c4 = HCHAIN;
unsigned char c5 = LK_ALIAS;
int f(int a, int b, int *p) {
  int x = 0;
  int r = NOT(a, b);
  r += DIV(p);
  r += OLD(1) + PRINTV(r);
  r += OLDV;
  TWICE k = 0;
  ELSE(a, b);
  unsigned char w[2] = { LK_LIMIT, HVAL };
  return r + k + x + HNOT(x, b) + HDIV(p) + w[0];
}
PK int pk;
#define ZERO 0.0
double z0 = ZERO + LK_ZERO;
double ld = LK_TINY;
const char *le = LK_ESC;
unsigned long long lu = LK_BIG;
int lmc = LK_MC;
const char *ll = LK_LOG("\q");
int g2(int a, int b, int *p) {
  int x = 0;
  int r = LK_NOT(a, b);
  r += LK_DIV(p);
  LK_TWICE k = 0;
  LK_ELSE(a, b);
  return r + k + x;
}
LK_PK int lpk;
