int g(void);
int h(void) {
  if (g) return 1;
  if (&g) return 2;
  if (!g) return 3;
  return g ? 1 : 2;
}
int nq(const char *const *v, char ***u, char *const *k) {
  char **w = v;
  const char *const *x = v;
  const char ***y = u;
  char *const *z = v;
  char **m = k;
  return *w != 0;
}
