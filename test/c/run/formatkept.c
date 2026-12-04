/* printf's and scanf's calls that clang takes with no word: the promotions, the sign, the typedefs' modifiers, an enumeration
   by its underlying type, pointers for %p, %%, a '*' amount, positional arguments, a literal's pieces over lines, gettext's
   format, a format with no conversion, a va_list's format, a format attribute's function (1.6.109) */
#include <stdio.h>
#include <stdarg.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
enum E { E0, E1, E2 };
__attribute__((format(printf, 2, 3))) static int logto(char *buf, const char *f, ...) { va_list ap; va_start(ap, f); int n = vsprintf(buf, f, ap); va_end(ap); return n; }
static int fn(void) { return 3; }
int main(int argc, char **argv) {
  char c = 'a'; signed char sc = -2; unsigned char uc = 200; short sh = -3; unsigned short us = 60000; int i = -4; unsigned u = 5u;
  long l = -6; unsigned long ul = 7; long long ll = -8; unsigned long long ull = 9; size_t z = 10; ptrdiff_t pd = -11; intmax_t im = 12;
  float f = 1.5f; double d = 2.25; long double ld = 3.5L; _Bool b = 1; enum E e = E2; int n = 0; char buf[64];
  printf("%c %d %u %hhd %hhu %hd %hu %d %u %x %o\n", c, sc, uc, sc, uc, sh, us, i, u, u, u);
  printf("%ld %lu %lld %llu %zu %td %jd %zx\n", l, ul, ll, ull, z, pd, im, z);
  printf("%f %.2f %e %g %a %Lf %lf\n", f, d, d, d, 1.0, ld, d);
  printf("%d %d %d %u %d %c %c\n", b, e, E1, e, sh, (short)66, 65);
  printf("%s %.3s %5s|%-5s|\n", "abc", "abcdef", "ab", "ab");
  printf("%d %p %d%%\n", (void *)&i != (void *)0, (void *)0, 50);
  printf("%*d|%-*d|%.*f\n", 5, i, 4, i, 2, d);
  printf("%2$s %1$s\n", "world", "hello");
  printf("%d"
         " %d"
         " %s\n", i, (int)u, "end");
  printf("%n%d\n", &n, 7);
  printf("%d\n", n);
  printf("no conversion\n");
  printf(argc > 5 ? "%d\n" : "%d!\n", argc);
  logto(buf, "%d-%s-%ld", 1, "two", 3L);
  printf("%s %d\n", buf, (int)strlen(buf));
  printf("%x %X %#x %08.3f %+d % d\n", 255u, 255u, 255u, d, i, i);
  printf("%d %ld\n", fn(), (long)sizeof(int));
  int si = 0; long sl = 0; char word[16]; unsigned su = 0; float sf = 0; double sd = 0;
  int got = sscanf("12 34 xyz 56 7.5 8.25", "%d %ld %15s %u %f %lf", &si, &sl, word, &su, &sf, &sd);
  printf("%d %d %ld %s %u %.1f %.2f\n", got, si, sl, word, su, sf, sd);
  return 0;
}
