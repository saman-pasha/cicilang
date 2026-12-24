extern "C" int printf(const char *, ...);
struct { struct { struct { int a = 7; int f() { return a; } } in; int b = 8; } in; } in; struct A { struct { struct { int k = 1; } x; int y = 2; } x; int z = 3; } x;
union { struct { struct { int a; int g() { return a; } } u; } u; int l; } u = { { { 5 } } }; namespace n { struct { struct { int a = 17; } in; } in; }
int main() { struct { struct { struct { int a = 9; int f() { return a; } } in; int b = 10; } in; } in2; struct { struct { int q = 11; } in3; } in3;
  printf("%d %d %d %d %d %d\n", in.in.in.f(), in.in.b, x.x.x.k, x.x.y, x.z, u.u.u.g()); printf("%d %d %d %d\n", in2.in.in.f(), in2.in.b, in3.in3.q, n::in.in.a); }
