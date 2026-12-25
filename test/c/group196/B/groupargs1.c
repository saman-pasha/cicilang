struct ai { int f; struct ai *n; }; int gi(char *, char *, const struct ai *, struct ai **); struct ai *rd(int *); int g2(char *, struct ai); int g3(struct ai, char *);
void f1(struct ai h, struct ai *r, char *d) {
  gi("a", 80, h, &r);
  gi("a", h, 80, &r);
  gi("a", h, h, h);
  gi(1, 2, h, h);
  g2(80, 3);
  g3(3, 80);
  h = rd(d);
  h = rd(3);
  h = rd(h);
  r = rd(h);
  gi("a", "b", h, 3);
  int k = gi(1, "b", h, 3);
}
