/* A LIBRARY HEADER'S MACRO DEFINED AGAIN BY THE FILE, for the driver gate (1.6.167; lk_defs.h and the C library's <stdio.h>):
   another body or other parameters is clang's `macro redefined' with its note at the header's line, the same body in other
   white space too; the same tokens, a name after its #undef and a name that the header does not define say nothing; the
   file's own second definition is noted at the file's first */
#include <lk_defs.h>
#include <stdio.h>
#define LK_LIMIT 8192
#define LK_NAME "lk"
#define LK_MAX(a, b) ((a) > (b) ? (a) : (b))
#define LK_MAX(x, y) ((x) > (y) ? (x) : (y))
#define LK_EMPTY 1
#define LK_SAME (1 + 2)
#define LK_SAME (1+2)
#define LK_ALIAS 4096
#undef LK_GONE
#define LK_GONE 8
#define LK_OWN 1
#define LK_OWN 2
#define LK_WIDE(x) 70000
#define EOF 3
#define BUFSIZ BUFSIZ
int main(void) { return LK_LIMIT == 8192 && LK_GONE == 8 && EOF == 3 ? 0 : 1; }
