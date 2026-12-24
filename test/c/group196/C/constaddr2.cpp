// ... through references, a class's static array and a namespace's (1.6.196)
extern "C" int printf(const char *, ...);
int gi = 3; int &rf = gi; int *prf = &rf; thread_local int ts = 4; int *pts = &ts; struct S { int a; static int st[2]; }; int S::st[2] = {5, 6}; int *ps = S::st, *ps1 = &S::st[1]; S so = {8}; S &rso = so; int *pr = &rso.a; int (&ra)[2] = S::st; int *pra = ra, *pra1 = &ra[1];
namespace n { int na[] = {1, 2}; const int nc = 1; int *np = na + nc, *np2 = &na[nc]; } int *q = n::na, *q1 = &n::na[1]; char *const buf[] = {0}; void f(); void (*fp)() = &f; void f() {}
int main() { printf("%d %d %d %d %d %d %d %d\n", *prf, *pts, *ps, *ps1, *pr, *pra, *pra1, *n::np); printf("%d %d %d %d\n", *n::np2, *q, *q1, fp == f); }
