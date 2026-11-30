/* GCC's weak pragmas (1.6.88): `#pragma weak A = B', a weak alias of a function and of an object, and `_Pragma("weak X")'
   and its alias form, beside clang's outputs */
int printf(const char *, ...);
int g(void) { return 7; }
int g2(void) { return 9; }
int v = 3;
#pragma weak h = g
int h(void);
#pragma weak wv = v
extern int wv;
_Pragma("weak h2 = g2")
int h2(void);
_Pragma("weak w")
int w(void);
int main(void) {
  printf("%d %d %d %d\n", h(), wv, h2(), w ? 1 : 0);
  return 0;
}
