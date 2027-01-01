int x; _Alignas(struct T9 { int a; }) int y; struct T9 z;
_Alignas(union U3 { long b; char c; }) char q; union U3 w = { 5 };
_Alignas(enum E4 { A4 = 7, B4 }) char r; enum E4 e = B4;
struct H { _Alignas(struct In { double d; }) char c; }; struct In in = { 2.0 };
int f(void) { _Alignas(struct Loc { int k; }) int v = 3; struct Loc l = { 4 }; return v + l.k; }
int g(void) { return _Alignof(struct Al { long long m; }) + sizeof(struct Al); }
extern int printf(const char *, ...);
int main(void) { z.a = 1; printf("%d %ld %d %d %d %d %d\n", z.a, w.b, e, A4, (int)in.d, f(), g()); return 0; }
_Alignas(enum { Q = 3 }) char qq; int ww = Q;
