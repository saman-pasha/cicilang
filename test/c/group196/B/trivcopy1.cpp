// what is copied by its bytes and what is constructed: a class's trivial members are its bases' and its members' too (1.6.196)
#include <algorithm>
#include <cstdio>
#include <type_traits>
#include <vector>
struct W { W() {} int a; };
struct I { int a = 1; };
struct Dc { Dc(const Dc &) = delete; Dc() = default; int a; };
struct Mo { static int copies; Mo(Mo &&o) : a(o.a + 1) {} Mo(const Mo &o) : a(o.a + 10) { copies++; } Mo() : a(7) {} Mo &operator=(const Mo &o) { a = o.a + 100; return *this; } int a; };
int Mo::copies = 0;
struct Bn : Mo { int d = 0; };
struct Mm { Mo m; int d; };
struct Bw : W { int d; };
struct Vb : virtual I { int c; };
struct Ds { ~Ds() {} int a; };
struct Dd { ~Dd() = default; int a; };
struct Ex { explicit Ex(int) : a(1) {} int a; };
struct Am { Ds d[2]; };
struct Nx { Nx() noexcept {} Nx(Nx &&) noexcept {} Nx(const Nx &) {} int a; };
struct Bx : Nx { int k; };
struct Dy { virtual int f() { return 1; } int a; };
struct Mv { Mv() = default; Mv(Mv &&) = default; Mv &operator=(Mv &&) = default; int a; };
template <class T> void p(const char *n) {
  std::printf("%s %d %d %d %d %d %d", n, std::is_trivially_copyable_v<T>, std::is_trivial_v<T>, std::is_trivially_copy_constructible_v<T>, std::is_trivially_move_constructible_v<T>, std::is_trivially_destructible_v<T>, std::is_trivially_copy_assignable_v<T>);
  std::printf(" %d %d %d\n", std::is_trivially_default_constructible_v<T>, std::is_nothrow_move_constructible_v<T>, std::is_nothrow_move_assignable_v<T>);
}
int main() {
  p<W>("W"); p<I>("I"); p<Dc>("Dc"); p<Mo>("Mo"); p<Bn>("Bn"); p<Mm>("Mm"); p<Bw>("Bw"); p<Vb>("Vb"); p<Ds>("Ds"); p<Dd>("Dd"); p<Ex>("Ex"); p<Am>("Am"); p<int[3]>("arr");
  p<Nx>("Nx"); p<Bx>("Bx"); p<Dy>("Dy"); p<Mv>("Mv"); p<int>("int"); p<const int>("cint"); p<int &>("ref"); p<int *>("ptr"); p<std::vector<int>>("vector"); p<const I>("cI");
  typedef int A[3];
  std::printf("%d %d\n", std::is_constructible_v<A, const A &>, std::is_trivially_constructible_v<A>);
  Bn a[2], b[2]; std::copy(a, a + 2, b); std::printf("%d\n", b[1].a);
  std::vector<Bn> v(1); v.reserve(100); std::printf("%d %d\n", v[0].a, Mo::copies);
  std::vector<Mm> q(3); std::vector<Mm> r = q; r.insert(r.begin(), q[0]); std::printf("%d %d\n", r[0].m.a, r[3].m.a);
  Bn *n = new Bn[3]; Mm *m = new Mm[2]; Bn *c = new Bn[2]();
  std::printf("%d %d %d\n", n[2].a, m[1].m.a, c[1].a);
  Bn s[2]; Mm t[2]; Bn u = s[1]; Mm w = t[0]; Bn z[2] = { s[0], s[1] };
  std::printf("%d %d %d %d %d\n", s[1].a, t[1].m.a, u.a, w.m.a, z[1].a);
  delete[] n; delete[] m; delete[] c;
  return 0;
}
