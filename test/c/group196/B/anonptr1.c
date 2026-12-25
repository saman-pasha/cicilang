struct { int k; long num; } a, *pa; struct { int z; } b, *pb; union { int q; } u, *pu; struct S { int z; } s, *ps;
void f1(void) { pa = pb; pb = &a; pb = ps; ps = pb; pu = pa; pa = &u; pa = (void *) pb; pa = &a; pb = &b; if (pa == pb) return; }
typedef struct { int k; char num; } A; typedef struct { char z; } B; void f2(A *x, B *y) { x = y; y = x; f2(y, x); }
int f3(A *x) { return _Generic(x, B *: 1, A *: 2); }
