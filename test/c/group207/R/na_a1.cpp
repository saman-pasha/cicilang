extern "C" int printf(const char *, ...);
namespace c0 {
struct T { int v; T(int a = 7) : v(a) {} ~T() {} }; int run() { T (*q)[2] = new T[2][2]{{1, 2}, {3}}; int r = q[0][0].v + q[1][0].v * 10 + q[1][1].v * 20; delete[] q; return r; }
}
namespace c1 {
struct T { int v; T(int a = 7) : v(a) {} ~T() {} }; int run() { T (*q)[2] = new T[3][2]{1, 2, 3}; int r = q[0][0].v + q[1][0].v * 10 + q[1][1].v * 20 + q[2][1].v; delete[] q; return r; }
}
namespace c2 {
struct T { int v; T(int a = 7) : v(a) {} ~T() {} }; int run(int n) { T (*q)[2] = new T[n + 2][2]{{1, 2}, {3}}; int r = q[0][0].v + q[1][0].v * 10 + q[1][1].v * 20 + q[2][1].v; delete[] q; return r; }
}
namespace c3 {
struct T { int v; T() : v(3) {} T(const char *) : v(4) {} ~T() {} }; int run(int n) { T (*q)[2][2] = new T[n][2][2]{{{"a"}, {}}}; int r = q[0][0][0].v * 100 + q[0][0][1].v * 10 + q[0][1][1].v; delete[] q; return r & 255; }
}
namespace c4 {
struct A { int a, b = 5; ~A() {} }; int run() { A (*q)[2] = new A[2][2]{{{1}, {2, 3}}, {{4}}}; int r = q[0][0].b + q[0][1].b * 10 + q[1][0].a * 3 + q[1][1].a + q[1][1].b; delete[] q; return r; }
}
namespace c5 {
typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2]; int run() { R *q = new R[2]{{1, 2}, {3}}; int r = q[1][1].v; delete[] q; T *w = new R{4}; r = r * 10 + w[1].v; delete[] w; return r; }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run());
  printf(" = %d\n", c1::run());
  printf(" = %d\n", c2::run(argc));
  printf(" = %d\n", c3::run(argc));
  printf(" = %d\n", c4::run());
  printf(" = %d\n", c5::run());
}
