int g(int a) { return a + 1; }
int g(double a) { return 40; }
int g(int, int);
void g(char *) noexcept;
struct S { int k; };
typedef void (*FP)(char);
int *a() { return g; }
int main() {
  bool b = g;
  int *p = g;
  int i = &g;
  FP f = g;
  void (&r)(char) = g;
  char (*s)(int) = g;
  FP u[2] = { g };
  void *z = g;
  int (*n)(int, int) noexcept = g;
  FP bb{g};
  static FP st = g;
  FP *nw = new FP(g);
  return 0;
}
