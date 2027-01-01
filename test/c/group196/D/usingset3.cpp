extern "C" int printf(const char *, ...);
struct A { int c(int) const { return 30; } int c(int) { return 31; } int d(int) & { return 1; } int d(int) && { return 2; } int e(long, int) { return 50; } int e(char *, int) { return 51; } };
struct B : A { using A::c; int c(int) const { return 35; } int d(int) && { return 4; } using A::d; };
template <class T> struct X { int f(T) { return 1; } int f(T *) { return 2; } int f(const T &, int) { return 3; } int f(T *, int) { return 4; } };
struct Y : X<int> { int f(int) { return 11; } using X<int>::f; int f(const int &, int) { return 13; } };
struct Z : X<int> { int f(int) { return 11; } using X::f; int f(const int &, int) { return 13; } };
template <class T> struct W : X<T> { using X<T>::f; int f(T) { return 21; } int f(const T &, int) { return 23; } };
int main() { B b; const B cb; printf("%d %d %d %d\n", b.c(1), cb.c(1), b.d(1), B().d(1)); Y y; Z z; W<int> w; int i = 0; printf("%d %d %d %d\n", y.f(1), y.f(&i), y.f(1, 2), y.f(&i, 2)); printf("%d %d %d %d\n", z.f(1), z.f(&i), z.f(1, 2), z.f(&i, 2)); printf("%d %d %d %d\n", w.f(1), w.f(&i), w.f(1, 2), w.f(&i, 2)); return 0; }
