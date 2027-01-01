/* an enumeration that two statements or two blocks of a function define again, its enumerators named in the declaration itself (1.6.218) */
int g(int x) {
  if (x == (enum K { L = 2 })2) return L;
  if (x == (enum K { L = 2 })3) return L + 1;
  return 4;
}
int w(int x); int fr(int x); int main(void) { return g(2) + g(3) + g(5) + w(2) + fr(1); }
int w(int x) { while (x == (enum K { L = 2 })2) x = L + 1; while (x == (enum K { L = 3 })3) x = L + 4; while (x == (enum K { L = 3 })8) x = L; switch ((enum K { L = 7 })x) { case L: return 1; default: ; } switch ((enum K { L = 7 })x) { case L: return 1; default: return 2; } }
int fr(int x) { for (enum K { L = 2 } k = L; k < 4; k++) x += k + L; for (enum K { L = 2 } k = L; k < 4; k++) x += k; do x++; while (x < (enum K { L = 2 })2); do x++; while (x < (enum K { L = 2 })3); return x; }
