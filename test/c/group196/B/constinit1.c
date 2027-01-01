struct S { const int a; int b; }; struct T { int k; struct S s; }; union U { const int a; int b; }; typedef const int ci; struct N { const int *p; }; struct V { const int a, b; };
int g(void) { const int a[3]; const struct S s; struct S s2; struct T t; union U u; ci c; struct N n; int *const p; static const int st; struct S arr[2]; volatile const int vc; const float f1, f2; struct V v; extern const int e; register const int r;
  for (const int i;;) break;
  const int z = 1; const int *q; return 0; }
_Bool b1(_Bool b) { return b >= 0; }
_Bool b2(_Bool b) { return b <= 1; }
_Bool b3(_Bool b) { return 1 < b; }
_Bool b4(_Bool b) { return b > 0; }
_Bool b5(_Bool b) { return b < 1; }
_Bool b6(_Bool b, int a) { return (a > 1) >= 0; }
_Bool b7(_Bool b, int a) { return b == 1; }
_Bool b8(_Bool b, int a) { return 0 > b; }
_Bool b9(_Bool b, int a) { return b != 0; }
int main(void) { return 0; }
