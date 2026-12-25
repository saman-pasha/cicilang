// a compound assignment's error of a warning's group, said once, and a type that nothing tells (1.6.214)
struct item { int id; struct item *next; };
int rd(int *);
int f(int s, int *p, struct item *l) {
  s += p;
  p -= p;
  s += l;
  s = _Generic(nosuch, int: 1);
  s -= rd(3);
  return _Generic(nosuch2, int *: 1, default: 2) + s;
}
