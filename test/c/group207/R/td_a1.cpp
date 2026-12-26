extern "C" int printf(const char *, ...);
namespace c0 {
typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2]; R g; int run() { R a; return a[1].v + g[0].v + sizeof(R); }
}
namespace c1 {
typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2], *P; int run() { R a; P p = a; return p->v; }
}
namespace c2 {
int run() { typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2], *P; R a; P p = a; typedef struct Q { int v; } W[3]; W w = {{1}, {2}, {3}}; T t(2); Q q{4}; return p->v + w[1].v + t.v + q.v; }
}
namespace c3 {
namespace n { typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2], *P; typedef const struct K { int v = 3; } *PK, KK; } struct O { typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2], *P; R r; }; int run() { n::R a; n::P p = a; n::KK k; n::PK q = &k; O o; O::P z = o.r; return p->v + q->v + z[1].v; }
}
namespace c4 {
typedef struct T { int v; T *next; T(int a = 7) : v(a), next(0) {} int w(); } *P; int T::w() { return v; } int run() { T t; P p = &t; return p->w(); }
}
namespace c5 {
int run() { typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2]; T *w = new R{4}; int r = w[1].v; delete[] w; return r; }
}
namespace c6 {
typedef struct T { int v; T(int a = 7) : v(a) {} ~T() {} } R[2]; int run() { R *q = new R[2]{{1, 2}, {3}}; int r = q[1][1].v + q[0][1].v * 10; delete[] q; T *w = new R; r += w[1].v; delete[] w; return r; }
}
int main(int argc, char **) {
  printf(" = %d\n", c0::run());
  printf(" = %d\n", c1::run());
  printf(" = %d\n", c2::run());
  printf(" = %d\n", c3::run());
  printf(" = %d\n", c4::run());
  printf(" = %d\n", c5::run());
  printf(" = %d\n", c6::run());
}
