int nc = 3; const int cc = 4; int ff(void);
void g(int n) { constexpr int k;
  constexpr int a = nc; constexpr int b = cc; constexpr int c = ff(); constexpr int d[2] = { 1, nc }; constexpr int *q = &n;
  static constexpr int *r = &nc; constexpr int e = (int) 2.5; constexpr int f = sizeof(int); constexpr char h[] = "ab"; constexpr const char *s = "x";
  constexpr struct { int *p; } t = { &nc }; constexpr struct { int *p; } u = { 0 }; constexpr double x = 1e400; constexpr float y = 1e40; constexpr float z = 1.0 / 3; constexpr float w = 1.0f / 3;
  constexpr unsigned long long ul = -1LL; constexpr signed char sc = 200; constexpr int big = 0xffffffff; constexpr int fl = 1.0f; constexpr long lg = 1 << 20; constexpr double dd = 1ULL << 62; constexpr float g1 = 1 << 24;
  constexpr int arr2[] = { [2] = 1.5 }; constexpr _Bool bb = 1.0; constexpr _Bool b0 = 0; constexpr int nul = nullptr; constexpr int *np = nullptr; constexpr int *np2 = (void *) 0; constexpr int dv = 1 / 0;
  constexpr unsigned char ue = 'a'; constexpr char cu = '\xff'; constexpr auto au = 3; constexpr auto fa = 1.5; }
enum E1 { A1 = 300 }; constexpr unsigned char ec = A1; constexpr enum E1 ed = 5; constexpr unsigned bf = 1.5f;
struct S { const int a; volatile int b; }; union U { int i; _Atomic int j; }; void h(void) { constexpr struct S s = { 1, 2 }; constexpr union U u = { 1 }; constexpr struct S *sp = 0; volatile constexpr int vv = 1; constexpr int *restrict rp = 0; }
constexpr int cf(int a);
void pf(constexpr int a) { for (constexpr int i = 0; i < 3; ) ; }
