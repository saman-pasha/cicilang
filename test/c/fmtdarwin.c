/* Darwin's format conversions and the length modifier L, for the driver gate (1.6.166): built for a Darwin target and for
   Linux, each line of warnings clang's -- %D, %O and %U, L before an integer conversion, wint_t an int on Darwin */
int printf(const char *, ...);
int scanf(const char *, ...);
int sprintf(char *, const char *, ...);
typedef __WINT_TYPE__ wint_t;
typedef __WCHAR_TYPE__ wchar_t;
enum UE { U0, U1 = 4000000000u };
enum SE { S0 = -1, S1 };
void f(long l, unsigned long ul, int i, long long ll, wint_t w, enum UE ue, unsigned u, long double ld, char *buf, enum SE se, short sh, unsigned char uc, wchar_t wc) {
  printf("%D %O %U\n", l, ul, ul);
  printf("%D %O %U\n", i, u, u);
  printf("%lD %hD %llU\n", l, i, ul);
  printf("%Ld %Li %Lo %Lu %Lx %LX\n", ll, ll, ll, ll, ll, ll);
  printf("%lc %lc %lc %lc\n", w, ue, u, i);
  printf("%lc %lc %lc %lc\n", se, sh, uc, wc);
  printf("%lc %lc\n", l, ll);
  printf("%Lf %La\n", ld, ld);
  scanf("%D %O %U", &l, &ul, &ul);
  scanf("%D %O %U", &i, &u, &u);
  scanf("%Ld %Lu", &ll, &ll);
  sprintf(buf, "%D%U", l, ul);
  printf("%C %S\n", w, (wchar_t *)0);
  printf("%C %S\n", i, "s");
  printf("%5D|%-8.3U|%#O\n", l, ul, ul);
}
/* the conversion as written in a flag's and a length modifier's words (1.6.166): `'U' conversion specifier' on a Darwin target */
void fmt_written(unsigned u, int i, long l, unsigned long ul) {
  printf("%#U %+U % U %+D %#O %0U\n", u, u, u, i, u, u);
  printf("%LD %LU %LO %hU %llU %zU\n", l, ul, ul, u, ul, ul);
  scanf("%LD %hO %llU", &l, &u, &ul);
}
