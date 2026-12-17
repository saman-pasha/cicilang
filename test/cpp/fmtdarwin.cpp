/* The same in C++, and scoped enumerations, which say nothing, their pointers and their star amounts, for the driver gate
   (1.6.166) */
extern "C" { int printf(const char *, ...);
int scanf(const char *, ...);
int sprintf(char *, const char *, ...); }
typedef __WINT_TYPE__ wint_t;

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
enum class CE : unsigned { C0, C1 };
enum CU : unsigned { CU0 };
enum CS : int { CS0 };
enum CC : char { CC0 };
enum CL : long { CL0 };
void g(CE ce, CU cu, CS cs, CC cc, CL cl, bool b) {
  printf("%lc %lc %lc %lc %lc %lc\n", ce, cu, cs, cc, cl, b);
  printf("%c %c %c %c %c %c\n", ce, cu, cs, cc, cl, b);
  printf("%D %U %O\n", ce, cu, cs);
}
enum class EU : unsigned { A };
enum class EI : int { A };
enum class EL : long { A };
enum class EC : char { A };
enum class ES : short { A };
enum class EUL : unsigned long { A };
enum class EUC : unsigned char { A };
void g2(EU eu, EI ei, EL el, EC ec, ES es, EUL eul, EUC euc) {
  printf("%d %d %d %d %d %d %d\n", eu, ei, el, ec, es, eul, euc);
  printf("%u %u %u %u %u %u %u\n", eu, ei, el, ec, es, eul, euc);
  printf("%ld %ld %ld %ld %ld %ld %ld\n", eu, ei, el, ec, es, eul, euc);
  printf("%c %c %c %c %c %c %c\n", eu, ei, el, ec, es, eul, euc);
  printf("%lc %lc %lc %lc %lc %lc %lc\n", eu, ei, el, ec, es, eul, euc);
  printf("%x %x %x %x %x %x %x\n", eu, ei, el, ec, es, eul, euc);
  printf("%hhd %hd %lu %zu %hhu %hu %llu\n", eu, ei, el, ec, es, eul, euc);
}

enum UU : unsigned { UA };
enum UL2 : long { UB };
void h(EU eu, EL el, UU uu, UL2 ul, EU *peu, UU *puu) {
  scanf("%d %u %ld", &eu, &el, peu);
  scanf("%d %u %ld", &uu, &ul, puu);
  printf("%d %u %ld %s %p %f\n", uu, ul, uu, eu, el, eu);
  printf("%*d %.*d\n", eu, 1, el, 2);
}
