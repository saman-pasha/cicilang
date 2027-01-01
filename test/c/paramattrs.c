// a parameter's attributes are the parameter's (1.6.169): GCC's warn_unused_result, weak, deprecated, pure, format and gnu_inline
// on a parameter left their notes for the function -- a call thrown away was warned of, a use of the function `deprecated';
// deprecated with arguments that are no strings is no attribute; gnu_inline in a body is no attribute of the body's function
int printf(const char *, ...);
int p1(float a, double *p __attribute__((warn_unused_result))) { (void)a; (void)p; return 1; }
int p2(char *p __attribute__((deprecated))) { return 2; }
int p3(char *p __attribute__((weak))) { return p != 0; }
int p4(int (*cb)(const char *, ...) __attribute__((format(printf, 1, 2))), int n) { return cb("%d\n", n); }
int p5(int a __attribute__((pure)), int b __attribute__((const))) { return a + b; }
void p6(float a, double *p __attribute__((gnu_inline))) { (void)a; (void)p; }
void p7(void) { float * __attribute__((gnu_inline)) v = 0; (void)v; }
int p10(void) { short v __attribute__((deprecated("s", "t"))) = 4; return v; }
int p11(void) { short v __attribute__((deprecated())) = 5; return v; }
void __attribute__((weak)) p12(int a) { (void)a; }
int main(void) {
  p1(1, 0);
  p2(0);
  p3(0);
  p4(printf, 7);
  p5(1, 2);
  p12(1);
  return p10() + p11() - 9;
}
