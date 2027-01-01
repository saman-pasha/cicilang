extern "C" int printf(const char *, ...);
namespace c01 { struct V1 { int k, j; }; int run() { V1 s[] = {1, 2, 3, 4}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].j; } }
namespace c31 { struct B1 { int k; }; struct V1 : B1 { int j, l; }; int run() { V1 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } }
int go1() { printf("%d %d\n", c01::run(), c31::run()); return 0; }
namespace c32 { struct B2 { int k; }; struct V2 : B2 { int j, l; }; int run() { V2 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } }
namespace c02 { struct V2 { int k, j; }; int run() { V2 s[] = {1, 2, 3, 4}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].j; } }
int go2() { printf("%d %d\n", c02::run(), c32::run()); return 0; }
struct A3 { struct B3 { int k; }; struct V3 : B3 { int j, l; }; static int run3() { V3 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } };
struct V3 { int k, j; }; int run3() { V3 s[] = {1, 2, 3, 4}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].j; }
int go3() { printf("%d %d\n", run3(), A3::run3()); return 0; }
struct V4 { int k, j; }; int run4() { V4 s[] = {1, 2, 3, 4}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].j; }
struct A4 { struct B4 { int k; }; struct V4 : B4 { int j, l; }; static int run4() { V4 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } };
int go4() { printf("%d %d\n", run4(), A4::run4()); return 0; }
namespace c05 { struct V5 { int k, j; }; V5 g[] = {1, 2, 3, 4}; int run() { static V5 s[] = {1, 2, 3, 4}; V5 t[2] = {1, 2, 3, 4}; V5 u{5, 6}; return sizeof(s) / sizeof(s[0]) * 1000 + s[1].j * 100 + t[1].k * 10 + u.j + g[1].k; } }
namespace c35 { struct B5 { int k; }; struct V5 : B5 { int j, l; }; V5 g[] = {1, 2, 3, 4, 5, 6}; int run() { static V5 s[] = {1, 2, 3, 4, 5, 6}; V5 t[2] = {1, 2, 3, 4, 5, 6}; V5 u{7, 8, 9}; return sizeof(s) / sizeof(s[0]) * 1000 + s[1].l * 100 + t[1].k * 10 + u.k + g[1].l; } }
int go5() { printf("%d %d %d %d\n", c05::run(), c35::run(), (int)sizeof(c05::g), (int)sizeof(c35::g)); return 0; }
struct A6 { struct B6 { int k; }; struct V6 : B6 { int j, l; }; static int run() { V6 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } };
int go6() { printf("%d\n", A6::run()); return 0; }
struct A7 { struct B7 { int k; }; struct V7 : B7 { int j, l; }; };
int go7() { A7::V7 s[] = {1, 2, 3, 4, 5, 6}; printf("%d\n", (int)(sizeof(s) / sizeof(s[0]) * 100 + s[1].l)); return 0; }
struct A8 { struct V8 { int k, j, l; }; static int run() { V8 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } };
int go8() { printf("%d\n", A8::run()); return 0; }
struct B9 { int k; };
struct A9 { struct V9 : B9 { int j, l; }; static int run() { V9 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } };
int go9() { printf("%d\n", A9::run()); return 0; }
struct V10 { int k, j; };
struct A10 { struct V10 { int k, j, l; }; static int run() { V10 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } };
int go10() { V10 s[] = {1, 2, 3, 4}; printf("%d %d\n", A10::run(), (int)(sizeof(s) / sizeof(s[0]))); return 0; }
struct A11 { struct V11 { int k, j, l; }; static int run() { V11 s[] = {1, 2, 3, 4, 5, 6}; return sizeof(s) / sizeof(s[0]) * 100 + s[1].l; } };
struct V11 { int k, j; };
int go11() { V11 s[] = {1, 2, 3, 4}; printf("%d %d\n", A11::run(), (int)(sizeof(s) / sizeof(s[0]))); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
}
