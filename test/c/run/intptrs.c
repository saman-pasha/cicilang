/* intptrs.c -- an integer narrower than a pointer is widened by its sign before it is one (1.6.97), as clang widens it: a
   signed char's, a short's, an int's, an enumerator's and a parameter's -1 to all ones, an unsigned's and an unsigned
   short's to their own width, a long's and a bool's as they are; and a library's failure value compared with the program's */
#include <stdio.h>
#include <stdint.h>
#include <iconv.h>
enum e { MINUS = -1 };
static uintptr_t of_int(int k) { return (uintptr_t)(void *)k; }
static uintptr_t of_uint(unsigned k) { return (uintptr_t)(void *)k; }
int main(void) {
  signed char c = -1; short s = -1; int i = -1; unsigned u = -1; unsigned short us = -1; long l = -1; _Bool b = 1;
  void *ps[] = {(void *)c, (void *)s, (void *)i, (void *)u, (void *)us, (void *)l, (void *)b, (void *)MINUS};
  for (int k = 0; k < 8; k++) printf("%lx ", (unsigned long)(uintptr_t)ps[k]);
  printf("%lx %lx\n", (unsigned long)of_int(-2), (unsigned long)of_uint(-2));
  iconv_t cd = iconv_open("UTF-8", "NO-SUCH-CODE");
  printf("%d %d\n", cd == (iconv_t)-1, (iconv_t)i == cd);
  if (cd != (iconv_t)-1) iconv_close(cd);
  return 0;
}
