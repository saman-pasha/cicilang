#include <cstdio>
struct big { long a[6]; long *self; big() { for (long &x : a) x = 1; self = a; } big(const big &o) { for (int i = 0; i < 6; i++) a[i] = o.a[i] + 1; self = a; } long sum() const { long s = 0; for (long x : a) s += x; return self == a ? s : -1; } };
static big g; static big make() { return big(); } static big &same() { return g; } static const big &cs(int) { return g; }
struct h { big (*mk)(); big &(*sm)(); big m() const { return big(); } big &r() const { return g; } };
template <class F> long go(F f) { return f().sum(); }
int main() {
  big (*mk)() = make; big &(*sm)() = same; const big &(*c)(int) = cs; h x = {make, same}; auto l = [] { return big(); }; auto lr = []() -> big & { return g; };
  printf("%ld %ld %ld\n", mk().sum(), (*mk)().sum(), x.mk().sum()); sm().a[0] = 5; printf("%ld ", g.sum()); x.sm().a[1] = 7; printf("%ld ", g.sum()); lr().a[2] = 9; printf("%ld ", g.sum()); x.r().a[3] = 4; printf("%ld\n", g.sum());
  printf("%ld %ld %ld %ld %ld\n", c(1).sum(), l().sum(), x.m().sum(), go(make), go(same)); const big &k = mk(); printf("%ld\n", k.sum()); big *(*pp)() = [] { return &g; }; pp()->a[4] = 3; printf("%ld\n", (*pp()).sum());
  big (*arr[2])() = {make, make}; printf("%ld ", arr[1]().sum()); long *pk = &x.sm().a[5]; *pk = 8; printf("%ld\n", g.a[5]); return 0;
}
