#include <stdio.h>
typedef int I4 __attribute__((vector_size(16))); typedef float E4 __attribute__((ext_vector_type(4))); typedef int EI __attribute__((ext_vector_type(4))); typedef unsigned char U8 __attribute__((vector_size(8)));
#define p(n, X) do { __typeof__(X) v = X; printf("%s", n); for (int i = 0; i < (int)(sizeof(v) / sizeof(v[0])); i++) printf(" %g", (double)v[i]); printf("\n"); } while (0)
int main(void) { I4 a = {0, 1, 2, 0}, b = {5, 0, 7, 0}; E4 e = {0, 1.5, 0, 2}, g = {1, 2, 3, 4}; EI k = {1, -1, 0, 5}; int s = 3, z = 0; U8 u = {250, 1};
  p("eand", e && 2); p("eor", e || z); p("enot", !e); p("ek", s && k); p("sel", k ? e : g); p("sels", k ? e : 9); p("selt", k ? 1 : 2);
  I4 c = z ? a : b; p("cs", c); p("cv", s ? a : 4); p("cv2", z ? 4 : a); p("add", a + 1); p("sub", 10 - b); p("shl", a << 2); p("shr", 1 << a); p("uc", u + (unsigned char)10);
  a += 5; a *= b; p("asg", a); e *= 2; p("em", e); p("cmp", a > 3); p("neg", -b); p("bn", ~b); long l = (long)(__typeof__(int __attribute__((vector_size(8))))){1, 2}; printf("%ld\n", l);
  typedef int EI2 __attribute__((ext_vector_type(2))); EI2 t = 5L; p("e2", t); p("e2c", (EI2)5L); t = 6L; p("e2a", t);
  EI w = 7; p("spl", w); p("cast", (E4)3); p("bits", (I4)e); printf("%d\n", (e.xy == g.xy).x); return 0; }
