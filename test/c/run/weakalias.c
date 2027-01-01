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
#ifdef __ELF__   /* an undefined weak function: ELF's linker gives it the address 0; Mach-O's refuses the link (1.6.166) */
_Pragma("weak w")
int w(void);
#define W_THERE (w ? 1 : 0)
#else
#define W_THERE 0
#endif
int main(void) {
  printf("%d %d %d %d\n", h(), wv, h2(), W_THERE);
  return 0;
}
