template <class T> struct X { int f(T) { return 1; } int f(T *) { return 2; } };
struct Z : X<int> { int f(int) { return 11; } using X::f; };
int g(Z &z, int i) { return z.f(&i); }
