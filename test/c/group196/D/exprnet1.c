/* what a net of 86 expressions and statements showed: a type's name where a value stands, a record called, an extern beside a parameter, two defaults (1.6.196) */
typedef int T;
struct S { int a; };
int f1(void) { return T; }
int f2(void) { T = 5; return T + 1; }
int f3(void) { typedef int U; U = 5; int x = U; return x; }
int f4(struct S s, struct S *p, struct S (*fp)(void)) { return s() + p() + fp().a; }
int f5(int n) { extern int n; return n; }
int f6(int m) { { extern int k; k++; } extern long m; return m; }
int f7(int n) { return _Generic(n, default: 1, int: 3, default: _Generic(n, default: 2)); }
int f8(int n) { return sizeof(T) + (T)n + _Generic((T)n, T: 1, default: 2); }
int last(void) { return zz; }
