struct ai { int f; struct ai *n; }; struct ai *rd(int *); int g1(struct ai *);
void f5(char *d) { struct ai e = rd(d);
  while ((e = rd(d)) != 0) g1(e.n);
  int i = g1(3) + 1; i = (e = rd(0)).f; if (g1(4) + d) i = 2;
  return g1(d) + 1; }
