struct st { int a; } s; int *p; int k; int f2(int *, struct st); int f1(char *);
void g(char *c) {
  f2(p = 3, k);
  f2(p = c, 4);
  s = (p = 5);
  k = f1(p = c) + (s = 1);
  if ((p = 3) && (s = 2)) return;
  s = f1(k = c);
}
