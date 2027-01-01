#include <cstdio>
#include <utility>
struct A { int a; }; static A ga{3}; A mk(int k) { return A{k}; } A &mk(long) { return ga; } struct B : A { B(int k) { a = k; } }; B gb(5); B &mb(long) { return gb; } B mb(int k) { return B(k); }
struct L { operator A &() const { return ga; } }; L lf(int) { return L(); } L &lf(long) { static L l; return l; }
struct G { A &r; }; struct H { const A &c; A &&m; };
struct S { A &r; A x; S() : r(mk(1L)), x(mk(2)) {} A get() const { return x; } A &get() { return x; } A &&mv() { return std::move(x); } };
int f(A &r = mk(1L)) { return r.a; } int g(const A &r = mk(7)) { return r.a; } int h(A &&r = mk(8)) { return r.a; } int h2(A &&r = std::move(mk(1L))) { return r.a; }
int gi(int) { return 1; } int gv = 4; int &gi(long) { return gv; } int &&ri1 = gi(1); int &ri2 = gi(1L); const int &ri3 = gi(1); long &&ri4 = gi(1L); A &ra = mb(1L); A &&ra2 = mb(9);
template <class T> T &&fw(std::remove_reference_t<T> &t) { return static_cast<T &&>(t); }
int main() { G g1{mk(1L)}; H h1{mk(4), mk(5)}; S s; A &r = lf(1); A &r2 = lf(1L); A &&r3 = s.mv(); A &r4 = s.get(); auto l = [&q = mk(1L)] { return q.a; }; auto l2 = [q = mk(6)] { return q.a; }; G *p = new G{mk(1L)}; G arr[2] = {{ga}, {mk(1L)}}; bool c = s.x.a > 0; A &r5 = c ? mk(1L) : ga; const A &r6 = c ? mk(1) : mk(2); A &&r7 = c ? mk(11) : mk(12); A &r8 = (gv++, mk(1L));
  std::printf("%d %d %d %d %d %d %d %d %d %d %d\n", g1.r.a, h1.c.a, h1.m.a, s.r.a, r.a, r2.a, r3.a, r4.a, l(), l2(), p->r.a); std::printf("%d %d %d %d %d %d %d\n", f(), g(), h(), h2(), arr[1].r.a, r5.a, r6.a); std::printf("%d %d %d %d %d %d %d %d %d\n", r7.a, r8.a, ri1, ri2, ri3, (int)ri4, ra.a, ra2.a, fw<A>(ga).a); delete p; return 0; }
