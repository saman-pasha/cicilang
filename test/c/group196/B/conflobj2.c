// ... a parameter's name alone, which the lowering tells (1.6.214)
int printf(const char *, ...);
int f(int n, char *p) {
  char *n = "a";
  printf("%d %d\n", n, p);
  { int p = 3; printf("%d %s\n", p, p); }
  int p = 4;
  printf("%d %s\n", p, n);
  return n;
}
