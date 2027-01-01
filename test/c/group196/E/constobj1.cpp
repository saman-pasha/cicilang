// constant arrays of class objects, aggregates whose members construct, constexpr pointers and references: values of the program
struct S { int a; constexpr S(int x) : a(x) {} constexpr int f() const { return a * 2; } };
constexpr S ks[2] = { 1, S(2) };
static_assert(ks[1].a == 2, "");
static_assert(ks[1].f() == 4, "");
int arr[ks[0].a + 1];
constexpr S da[2] = {1, 2}, db(3), dc[1] = {4}; static_assert(da[1].a == 2 && db.a == 3 && dc[0].a == 4, "");
struct H { static constexpr S t[2] = {6, 7}; static const S u[2]; }; const S H::u[2] = {8, 9}; static_assert(H::t[1].a == 7, "");
template <class X> struct G { static constexpr X t[2] = {6, 7}; }; static_assert(G<S>::t[1].a == 7, "");
struct P { int a, b; }; constexpr P ps[2] = { {1, 2}, {3, 4} }; struct T { S s[2]; int k; };
constexpr T t = { { S(5), 6 }, 7 }; static_assert(t.s[1].a == 6 && t.k == 7 && ps[1].b == 4, "");
constexpr S m[2][2] = { { 1, 2 }, { 3, 4 } }; static_assert(m[1][0].f() == 6, ""); constexpr S el[2][2] = { 1, 2, 3, 4 }; static_assert(el[1][1].a == 4, "");
struct U { S s; int k; S t; }; constexpr U u{ S(5), 7, S(3) }; static_assert(u.s.a == 5 && u.t.f() == 6, "");
constexpr int z[2][2] = { {1, 2}, {3, 4} }; static_assert(z[1][0] == 3, ""); constexpr int w[2][2] = { 1, 2, 3, 4 }; static_assert(w[1][0] == 3, "");
constexpr const S &r = u.t; static_assert(r.a == 3, ""); constexpr const int *p = &z[1][1]; static_assert(*p == 4, ""); constexpr const int &q = z[0][1]; static_assert(q == 2, "");
constexpr int one[3] = {1, 2, 3}; constexpr const int *po = &one[1], *pe = one + 2; static_assert(po[1] == 3 && *pe == 3 && pe - po == 1 && po != pe, "");
constexpr int x = 3; constexpr const int *px = &x; static_assert(*px == 3, ""); constexpr const int &rx = x; static_assert(rx == 3, ""); constexpr const int *prx = &rx; static_assert(*prx == 3 && prx == px, "");
struct N { const N *next; int v; }; constexpr N n1 = {nullptr, 1}; constexpr N n2 = {&n1, 2}; static_assert(n2.next->v == 1, ""); static_assert(n1.next == nullptr && !n1.next, ""); static_assert(n2.next, ""); static_assert(n2.next == &n1, "");
constexpr const N *np = &n2; static_assert(np->next->v == 1, ""); static_assert(np != nullptr, "");
constexpr char cs[2][3] = {"ab", "cd"}; static_assert(cs[1][0] == 'c', ""); constexpr char c1[4] = "ab"; static_assert(c1[1] == 'b' && c1[3] == 0, ""); constexpr const char *names[2] = {"ab", "cd"}; static_assert(names[1][0] == 'c', "");
struct D { int a; int b = 7; }; constexpr D ds[3] = {{1}, {2, 3}}; static_assert(ds[0].b == 7 && ds[1].b == 3 && ds[2].b == 7, "");
constexpr double d2[2][2] = {{1.5, 2.5}, {3}}; static_assert(d2[1][0] == 3, ""); template <int I> struct Q { int v[I]; };
extern "C" int printf(const char *, ...);
int main() { constexpr const int *lp = &one[2]; static_assert(*lp == 3, ""); constexpr S lo[2] = {1, 2}; static_assert(lo[1].a == 2, ""); static constexpr S ls[2] = {1, 2}; static_assert(ls[1].a == 2, "");
  constexpr int lz[2][2] = {{1, 2}, {3, 4}}; static_assert(lz[1][0] == 3, ""); static constexpr S so(4); static_assert(so.a == 4 && so.f() == 8, "");
  constexpr const S &rr = ls[1]; static_assert(rr.a == 2, ""); constexpr const S *rp = ls + 1; static_assert(rp->f() == 4, "");
  Q<ks[1].a> q2; int k[lo[1].f()]; switch (2) { case ls[1].a: printf("%zu %zu %zu\n", sizeof(k), sizeof(arr), sizeof(q2)); }
  printf("%d %d %d %d %d %d\n", ks[1].a, H::u[1].a, r.a, *p, np->next->v, ds[2].b); return 0; }
