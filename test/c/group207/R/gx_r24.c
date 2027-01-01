int printf(const char *, ...);
enum { A = (1 ? -1 : 1u) > 0, B = (1 ? -1 : 1ul) / 2 > 100, C = (0 ? 1u : -1) > 0, D = (1 ? (char)-1 : 1u) == 4294967295u };
unsigned long g = (1 ? -1 : 1u), g2 = (1 ? -17 : 1ul); long g3 = (1 ? -1 : 1u); double d = (1 ? -1 : 1u), d2 = 0.5f + 33554431, d3 = (1 ? -1 : 0u) + 0.5, d4 = 1.0 + 9007199254740993l, d5 = 2.0f * 16777217, d6 = 9007199254740993l - 1.0; float f = 16777217 * 1.0f; long double l = 1.0f + 16777217;
int main(void) { long k = (1 ? -1 : 1u); double e = (1 ? -1 : 1u); int b = (1 ? -1 : 1u) > 0; printf("%d %d %d %d\n%lx %lx %ld %.17g %.17g %.17g %.17g %.17g %.17g %.9g %.20Lg\n%ld %.17g %d\n", A, B, C, D, g, g2, g3, d, d2, d3, d4, d5, d6, f, l, k, e, b); return 0; }
