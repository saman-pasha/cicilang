#include <stdio.h>
typedef int I4 __attribute__((vector_size(16))); typedef float E4 __attribute__((ext_vector_type(4))); typedef long L2 __attribute__((vector_size(16)));
#define p(n, X) do { auto v = X; printf("%s", n); for (int i = 0; i < (int)(sizeof(v) / sizeof(v[0])); i++) printf(" %g", (double)v[i]); printf("\n"); } while (0)
int main() { I4 a = {0, 1, 2, 0}, b = {5, 0, 7, 0}; E4 e = {0, 1.5, 0, 2}; int s = 3, z = 0; L2 l = {4, 0};
  p("and", a && b); p("or", a || b); p("ands", a && s); p("sor", z || a); p("not", !a); p("eand", e && 1.5f); p("enot", !e); p("lo", l || l); p("mix", (a && b) || !a);
  p("sel", a ? b : 9); p("selt", (a > 0) ? 1 : 2); I4 c = z ? a : b; p("cs", c); p("cv", s ? a : 4); return 0; }
