extern "C" int printf(const char *, ...);
int g = 100; int h(int a) { return 1; } int fn() { return 1; } enum { K = 1 }; typedef int Ty; const int ck = 1;
struct S { static int g; static int h; static int fn() { return 2; } enum { K = 2 }; typedef char Ty; static const int ck = 2; struct In { int z = 3; int a() { return g; } int b() { return h; } int c() { return fn(); } int d() { return K; } int e() { return sizeof(Ty); } int f() { return ck; } } in; };
int S::g = 200; int S::h = 2;
int main() { S s; printf("%d %d %d %d %d %d\n", s.in.a(), s.in.b(), s.in.c(), s.in.d(), s.in.e(), s.in.f()); }
