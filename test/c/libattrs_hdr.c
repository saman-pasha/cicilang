/* The same over the C library's own headers, for the driver gate (1.6.166): a function that its header marks, one that only
   clang's table marks (toupper, cbrt, nearbyint), the wide functions by the target's wchar_t, and a declaration's own
   attribute beside the builtin's -- pure is asked before const --, and const and pure on one declaration */
#include <wchar.h>
#include <ctype.h>
#include <math.h>
#include <stdlib.h>
#include <string.h>
#ifdef __cplusplus
extern "C" int own_fn(int);
#else
__attribute__((const)) double nan(const char *);
__attribute__((pure)) double nearbyint(double);
int own_fn(int);
/* const and pure on one declaration: clang's `'const' attribute imposes more restrictions; 'pure' attribute ignored', and the
   call is the const warning; on two declarations of one function both stand, and the call is the pure warning */
__attribute__((const, pure)) int both(int);
__attribute__((pure)) __attribute__((const)) int both_lists(int);
__attribute__((const)) int sep(int);
__attribute__((pure)) int sep(int);
__attribute__((pure)) int sep2(int);
__attribute__((const)) int sep2(int);
__attribute__((pure, const)) int defd(int x) { return x; }
#endif
void f(const wchar_t *w, const char *s, int i, double d, long l) {
  wcscmp(w, w);
  wcschr(w, L'a');
  wcslen(w);
  wcsncmp(w, w, 2);
  toupper(i);
  isdigit(i);
  nan(s);
  cbrt(d);
  nearbyint(d);
  rint(d);
  fabs(d);
  sin(d);
  pow(d, d);
  frexp(d, &i);
  abs(i);
  labs(l);
  strlen(s);
  atoi(s);
  own_fn(i);
  i = (toupper(i), 1);
#ifndef __cplusplus
  both(i);
  both_lists(i);
  sep(i);
  sep2(i);
  defd(i);
#endif
}
