extern "C" int printf(const char *, ...);
int v = 4; int tab[3] = { 1, 2, 3 }; struct S { int a; int b[2]; } gs = { 7, { 8, 9 } }; const char *str = "x";
namespace n { int w = 5; int arr[2] = { 3, 4 }; S *sp = &gs; namespace m { int z = 6; } }
int f(int *p) { return *p; }
int *g() { return &::v; }
int *g2() { return ::tab; }
int main() {
  int *p = &::v; int *q = ::tab; int *r = &::tab[1]; int *s = &::gs.a; int *t = ::gs.b; int *u = &n::w; int *x = n::arr + 1; int *y = &n::m::z; int *z = &::n::m::z;
  const char *c = ::str; S *sp = n::sp; int kk = n::sp->a; int &rr = ::v; int *w; w = &::v;
  printf("%d %d %d %d %d %d %d %d %d %s %d %d %d %d %d\n", *p, *q, *r, *s, *t, *u, *x, *y, *z, c, sp->a, kk, rr, *w, f(&::v) + *g() + *g2());
}
