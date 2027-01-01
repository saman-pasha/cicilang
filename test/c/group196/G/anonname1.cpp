extern "C" int printf(const char *, ...);
typedef struct { int a; } TT; typedef struct { int q; long r; } UU; int f(TT) { return 1; } int f(UU) { return 2; } template <class T> int cnt(T) { static int n; return ++n; }
int main() { TT t; UU u; cnt(t); cnt(t); printf("%d %d %d\n", f(t), f(u), cnt(u)); }
