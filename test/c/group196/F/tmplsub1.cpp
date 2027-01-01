extern "C" int printf(const char *, ...);
struct H { typedef int type; }; struct N { };
template <class T> typename T::type f(T a) { return 10; }
int f(int) { return 1; }
template <class T> int g(T a, typename T::type b = 0) { return 20; } int g(long) { return 2; }
template <class T, class U = typename T::type> int h(T a) { return 30; } int h(int) { return 3; } int h(N) { return 4; }
template <class T> auto k(T a) -> decltype(a.zz) { return 1; } int k(double) { return 5; }
int main() { H x; N y; printf("%d %d %d %d %d %d %d %d\n", f(3), f(x), g(3), g(x), h(3), h(x), h(y), k(3)); }
