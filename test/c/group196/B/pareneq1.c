#define EQ(a, b) (a == b)
#define ONE 1
struct S { int m; const int k; int a[2]; };
int g(void);
int f(int n, const int c, struct S *s, int *p, int a[3]) {
  int loc[3];
  if ((n == 1)) n = 3;
  if ((c == 1)) n = 3;
  if ((1 == n)) n = 3;
  if ((g() == n)) n = 3;
  if (((n == 1))) n = 3;
  if ((s->m == 1)) n = 3;
  if ((s->k == 1)) n = 3;
  if ((*p == ONE)) n = 3;
  if ((a[1] == 1)) n = 3;
  if ((loc == p)) n = 3;
  if (((n) == 1)) n = 3;
  if ((n + 1 == 1)) n = 3;
  if (((char)n == 1)) n = 3;
  if ((n == 1) || (n == 2)) n = 3;
  if ((n != 1)) n = 3;
  if (EQ(n, 1)) n = 3;
  if ((EQ(n, 1))) n = 3;
  for (; (n == 1);) n++;
  do { n++; } while ((n == 3));
  while ((n
      == 2)) n++;
  switch ((n == 2)) { default: ; }
  if ((n == 1) ? 1 : 0) n++;
  if ((n == 1)) n = 2; if (n == 1) n = 3; if ((n == 1)) n = 4;
  if ((n = 1)) n = 2;
  if (!(n == 1)) n = 2;
#define ID(x) x
  if ((ID(n == 1))) n = 2; if (ID((n == 1))) n = 2;
  return (n == 3) ? 1 : 0;
}
int main(void) { return 0; }
