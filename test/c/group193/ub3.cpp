// FLAGS: -w
extern "C" int printf(const char *, ...);
static union { int i; struct { unsigned a : 3, b : 5; }; }; static union { long l; struct { int p, q; }; };
namespace n { static union { int i; struct { unsigned a : 4; int z; }; }; int in() { return a + z; } } struct S { int a = 50, p = 60; int g() { return a + p + ::a; } };
int hid(int a) { return a + b; } int loc() { int p = 9; { int q = 1; p += q; } return p + q; }
int main() { a = 3; b = 6; p = 7; q = 8; n::a = 9; n::z = 20; a++; printf("%d %d %d %d %d %d\n", a + 1, (int)b, i & 255, p, q, n::in()); auto f = [] { return (int)a + q; }; auto g = [&](int a) { return a + p; }; S s; int *pp = &p; *pp += 1; for (int a = 0; a < 1; a++) printf("%d ", a); printf("%d %d %d %d %d %d\n", f(), g(2), s.g(), hid(100), loc(), p); }
