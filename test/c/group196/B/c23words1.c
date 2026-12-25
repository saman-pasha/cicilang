_Static_assert(1);
int printf(const char *, ...);
struct S { int a; _Static_assert(sizeof(int) == 4); };
[[nodiscard]] int nd(void);
enum E : int { EA };
int f(int n) {
  _Static_assert(1);
  switch (n) {
  case 1:
    int k = 2;
    return k;
  case 2:
    static int z;
    return z;
  case 3: {
    lab:
    int q = 3;
    return q;
  }
  default:
    typedef int T;
    T t = 1;
    return t;
  }
  l1: _Static_assert(1, "x");
  l2: l3: struct S s = { };
  int a[2] = {}, b = 0b11;
  char8:
  unsigned x = 1;
  for (;;) { l5: }
}
int g(int n) { if (n) goto e; return 1; e: }
int h(int) { return 1; }
int i1(int n) { switch (n) { case 1 ... 3: return 1; case 4: } return 0; }
