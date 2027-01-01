extern "C" int printf(const char *, ...);
template <class T> int g(T) { return 0; }
template <class T> int g(T, ...) { return 1; }
template <class T> int k(T *) { return 2; }
template <class T> int k(T, ...) { return 3; }
template <class T> auto f(T) -> typename T::type { return 4; } template <class T> int f(T, ...) { return 5; }
struct X { typedef int type; };
struct A { template <class T> int m(T *) { return 6; } template <class T> int m(T, ...) { return 7; } };
int main() { int a; A o; printf("%d %d %d %d %d %d %d\n", g(1, 2), k(&a), k(1), f(3), f(X(), 1), o.m(&a), o.m(1)); }
