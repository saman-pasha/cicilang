// what stays the run time's, or a plain word
extern "C" int printf(const char *, ...);
struct S { int a; constexpr S(int x) : a(x) {} S(const char *) : a(77) { printf("rt\n"); } int inc() { return ++a; } };
struct Dt { int a; Dt(int x) : a(x) {} ~Dt() { printf("~%d\n", a); } };
struct Dc { int a; constexpr Dc(int x) : a(x) {} ~Dc() { printf("~c%d\n", a); } }; const Dc k5[2] = {20, 21}; int h() { printf("h\n"); return 6; }
const S k1[2] = {1, h()}; S k2[2] = {1, 2}; const S k3[2] = {"x", 3}; const Dt k4[2] = {7, 8};
struct T { S s[2]; int k; }; const T t1 = {{1, h()}, 5}; T t2 = {{1, 2}, 5};
struct M { mutable int m; constexpr M(int x) : m(x) {} }; const M km[2] = {1, 2};
struct V { S s = S(9); int b = 4; }; const V vs[2] = {{}, {S(3), 1}}; constexpr V v0{};
struct R { const int &r; }; constexpr int g = 5; constexpr R rr = {g};
union Un { int i; double d; }; struct Hu { S s; Un u; }; const Hu hu = {S(1), {2}};
constexpr S grid[2][2] = {{1, 2}, {3, 4}};
S *addr() { return k2; }
int main() { k2[1].inc(); addr()[0].inc(); km[1].m = 40; printf("%d %d %d %d %d %d\n", k1[1].a, k2[0].a, k2[1].a, k3[0].a, k3[1].a, k4[1].a); printf("%d %d %d %d\n", t1.s[1].a, t1.k, t2.s[1].a, km[1].m);
  printf("%d %d %d %d %d %d %d\n", vs[0].s.a, vs[0].b, vs[1].s.a, vs[1].b, v0.s.a, rr.r, hu.u.i); const S *p = &k1[0]; printf("%d %d\n", p->a, (int)(sizeof k1 / sizeof k1[0])); }
