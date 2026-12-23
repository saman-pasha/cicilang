/* ... and what a for header may hold (1.6.196) */
extern int printf(const char *, ...);
struct P { int a, b; };
int main(void) {
  int n = 3, j, s = 0;
  for (;;) { if (s++ > 2) break; }
  for (j = 0; j < n; j++) s += j;
  for (int i = 0, k = n; i < k; i++, k--) s += i * k;
  for (int i = n > 2 ? 1 : 2; i < n ? 1 : 0; i = i ? i + 1 : n) s++;
  for (struct P p = { 1, 2 }; p.a < 4; p.a++) s += p.b;
  for (int *q = &s, i = 0; i < 2; i++) ++*q;
  for (; n; ) { n--; ; }
  { ; } { -1; +2; ~3; !4; *&s; &s; (void)0; }
  printf("%d %d\n", s, n); return 0;
}
