#define ANDC(a) (a && 5)
#define SELFCMP(a) (a == a)
#define ADDR(a) (&a == 0)
#define ID(x) x
#define EQ ==
#define CMPM(a, b) (a == b)
#define FIVE 5
#define AND &&
#define NUL 0
#define STR "x"
#define GTC(a) (a > 300)
int f(int a, unsigned char c, const char *s) {
  int n = 0;
  n += ID(a && 5);
  n += a && FIVE;
  n += a AND 5;
  n += ID(a == a);
  n += a EQ a;
  n += CMPM(a, a);
  n += ID(&a == 0);
  n += &a == NUL;
  n += &a EQ 0;
  n += CMPM(&a, 0);
  n += ID(s == "x");
  n += s == STR;
  n += CMPM(s, "x");
  n += ID(c > 300);
  n += GTC(c);
  n += c EQ 300;
  if (ID(&a)) n++;
  if (ID(f)) n++;
  if (ID(5) && ID(a)) n++;
  n += ADDR(a) + ANDC(a) + SELFCMP(a);
  return n;
}
int main(void) { return 0; }
