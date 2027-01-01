int printf(const char *, ...);
int main(void) {
  int s = 0;
  { enum { a, b = 5 } k = b; s += k; }
  for (enum { i, j = 3 } k = i; k < j; k++) { s += k * 10; }
  for (enum { m = 2, n } k = m, l = n; k < 4; k++) { int m = 100; s += m + l; }
  printf("%d\n", s);
  return 0;
}
