// a class's value that no conversion function of it makes the type of
struct C { operator int() const { return 0; } };
struct E { operator int *() const { return 0; } };
int f() {
  int *v = C();
  C c; int *w = c;
  int *x = E();
  double *y = E();
  int z = E();
  const char *s; s = c;
  return *x + z; }
struct Xc { explicit operator bool() const { return true; } operator float *() const { return 0; } };
int g(Xc x) { int a = x; bool b = x; return a; }
int h() { Xc x; return x; }
int k() { Xc x; bool c = x; return c; }
