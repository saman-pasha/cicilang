extern "C" int printf(const char *, ...);
namespace n {
template <class T> T twice(T a) { return a + a; } template <int N> int k() { return N; } struct S { static int z(int a) { return a + 1; } }; int arr(int a) { return a * 3; } int arr(double) { return 1; }
int c(int a) { return a; } int c(int a, int b) { return a - b; } double c(double d) { return d * 2; } namespace m { int c(const char *) { return 77; } } template <class T> T u(T a) { return a; } int u(int a, int b) { return a * b; }
}
namespace geo { int area(int r) { return 3 * r * r; } double area(double r) { return 3.5 * r * r; } int area(int a, int b) { return a * b; } }
int c(long) { return 5; } int t(int a) { return a + 1; } template <class T> int v(T a) { return (int) a + 2; }
int main() {
  int twice = n::twice(4); int k = n::k<6>(); int arr = n::arr(n::arr(1)); int z = n::S::z(twice); printf("%d %d %d %d\n", twice, k, arr, z);
  { auto twice = n::twice(2.5) + n::twice(1); printf("%g\n", twice); }
  int c = n::c(n::c(9, 2)); { double c = n::c(1.5); printf("%g\n", c); } { int c = n::m::c("x"); printf("%d\n", c); } { int c = ::c(3L); printf("%d\n", c); }
  int u = n::u(n::u(5), 3); static int s = 0; for (int c = n::c(2), i = 0; i < c; i++) s += n::c(i, 1); printf("%d %d %d\n", c, u, s);
  { int area = geo::area(2); printf("%d\n", area); } { double area = geo::area(2.0); printf("%g\n", area); } { int area(geo::area(3, 4)), k = 1; printf("%d %d\n", area, k); } { int area{geo::area(1) + geo::area(1, 1)}; printf("%d\n", area); }
  int t = ::t(3); int v = ::v(4); long w = ::t(1) + ::v(2L); printf("%d %d %ld\n", t, v, w); if (int v = ::v(5)) printf("%d\n", v);
}
