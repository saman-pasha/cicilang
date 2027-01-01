extern "C" int printf(const char *, ...);
struct A { struct B { int a; int f() { return a; } }; B in; } nest = { { 44 } };
int main() { printf("%d\n", nest.in.f()); }
