extern "C" int printf(const char *, ...);
union { struct { struct { int a; int f() { return a; } } d; } in; } nest = { { { 44 } } };
static struct { struct In { int a; int f() { return a * 2; } } in; } s2 = { { 3 } };
int main() { printf("%d %d\n", nest.in.d.f(), s2.in.f()); }
