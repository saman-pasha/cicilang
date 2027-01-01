#include <cstdio>
typedef int N; typedef char Z;
struct A { typedef long N; int a(N) { return 1; } int a(int) { return 2; } N m; N r() { N x = 5000000000L; return x; } };
struct O { typedef long N; typedef long Z; struct In { N m; Z z; N r() { N x = 5000000000L; return x; } int s() { return sizeof(N) + sizeof(z); } }; };
struct B { typedef long N; typedef long Z; };
struct D : B { N m; Z z; N r() { N x = 5000000000L; return x; } int s() { return sizeof(N) + sizeof(z); } static N st; int a(N, int) { return 7; } };
D::N D::st = 5000000000L;
struct E1 : O::In { N e; };
template <class T> struct TT { typedef T N; N m; N r() { return (N) 5000000000L; } };
int main() {
  A a; O::In i; D d; TT<long> t;
  printf("%d %d %d %ld\n", a.a(1L), a.a(1), (int) sizeof a.m, (long) a.r());
  printf("%d %d %d %ld\n", (int) sizeof i.m, (int) sizeof i.z, i.s(), (long) i.r());
  printf("%d %d %d %ld %ld %d\n", (int) sizeof d.m, (int) sizeof d.z, d.s(), (long) d.r(), (long) D::st, d.a(1, 2));
  printf("%d %ld %d\n", (int) sizeof t.m, (long) t.r(), (int) sizeof(E1));
}
