extern "C" int printf(const char *, ...);
struct B { static int f() { return 2; } int v = 7; };
int main() { struct T { static int f() { return 1; } int v = 3; }; { using T = B; T t; printf("%d %d\n", T::f(), t.v); } { typedef B T; printf("%d\n", T::f()); } T u; printf("%d %d\n", T::f(), u.v); }
