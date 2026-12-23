int printf(const char *, ...);
int f(int p) {
  const int n = 3, m = n * 2; const double d = 2.5; const unsigned char uc = 260; const long big = 1L << 33; static const int s = 4; const char ch = 'c'; const _Bool bo = 7; const int neg = -1;
  int a1[] = { [n] = 1, 5 };
  int *a2 = (int[n]){ 1, 2 };
  static double dd = n * 1.5;
  static long ll = big + m;
  static double dl[2] = { n * 1.5, d };
  int a3[(int)d + bo] = { 1 };
  char a4[ch] = "x";
  int a5[neg + 2] = { 9 };
  switch (p) { case n ... n + 1: return a1[3] + a1[4] + a2[1]; case 'd': return 7; }
  for (int i = 0; i < 1; i++) { const int k = 2; int b[k] = { 4, 5 }; p += b[1] + (int)sizeof b; }
  { int n = p; int c[n > 0 ? n : 1]; c[0] = 1; p += c[0]; }
  return (int)(dl[0] * 4) + (int)(ll >> 33) + (int)(dd * 2) + p + (int)sizeof a3 + (int)sizeof a4 + a5[0] + m + s + uc;
}
int main(void) { printf("%d %d %d\n", f(3), f(4), f(5)); return 0; }
