extern "C" int printf(const char *, ...);
struct V1 { static int n1; static int h() { return 5; } enum { A1 = 3 }; typedef int T1; int k; int f(this V1 &s) { T1 x = A1; return n1 + h() + x + s.k + s.g(); } int g() const { return 1; } int q(this const V1 &s) { return V1::h() + V1::n1 + sizeof(k) + s.V1::g(); } };
int V1::n1 = 10;
int go1() { V1 v{7}; printf("%d %d\n1", v.f(), v.q()); return 0; }
struct V2 { int k; int f(this V2 &s, int a) { return s.k + a; } int g(this V2 s) { return s.k * 2; } static int st(int i) { return i; } operator int(this V2 const &s) { return s.k + 100; } explicit operator bool(this V2 s) { return s.k == 7; } };
int go2() { V2 v{7}; int (*p)(V2 &, int) = &V2::f; int (*q)(V2) = &V2::g; int (*r)(int) = V2::st; auto a = &V2::f; int i = v; printf("%d %d %d %d %d %d\n", p(v, 1), q(v), r(3), a(v, 2), i, v ? 1 : 0); return 0; }
struct V3 { int k; int f() & { return 1; } int f() && { return 2; } int f() const & { return 3; } int f() const && { return 4; } int g(this V3 &) { return 1; } int g(this V3 &&) { return 2; } int g(this const V3 &) { return 3; } int g(this const V3 &&) { return 4; } };
int go3() { V3 v{}; const V3 c{}; printf("%d%d%d%d %d%d%d%d\n", v.f(), V3{}.f(), c.f(), ((const V3 &&)c).f(), v.g(), V3{}.g(), c.g(), ((const V3 &&)c).g()); return 0; }
struct V4 { int k; int g() const { return 1; } int q(this const V4 &s) { return sizeof(k); } };
int go4() { V4 v{7}; printf("%d\n", v.q()); return 0; }
struct V5 { int k; int g() const { return 1; } int q(this const V5 &s) { return s.V5::g(); } };
int go5() { V5 v{7}; printf("%d\n", v.q()); return 0; }
struct V6 { static int n6; static int h() { return 5; } int k; int q(this const V6 &s) { return V6::h() + V6::n6; } };
int V6::n6 = 10;
int go6() { V6 v{7}; printf("%d\n6", v.q()); return 0; }
struct V7 { static int n7; static int h() { return 5; } int k; int f(this V7 &s) { return n7 + h() + s.k + s.g(); } int g() const { return 1; } };
int V7::n7 = 10;
int go7() { V7 v{7}; printf("%d\n7", v.f()); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
}
