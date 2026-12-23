// records and pointers to them, an enumerator as a place, a compound assignment's result (1.6.196)
struct item { int id; };
static void show(struct item it) { }
enum { N = 4 };
int f(int s, int *p, struct item *l) {
  s += p;
  s -= p;
  s *= p;
  p += p;
  p -= p;
  s = s + p;
  N = 3;
  N++;
  N += 2;
  &N;
  int *q = &N;
  show(l);
  l = *l;
  struct item k = l;
  struct item *m = k;
  k = &k;
  double d = p;
  d += p;
  p = d;
  p *= 2;
  s &= 1.5;
  s <<= p;
  return *l;
}
