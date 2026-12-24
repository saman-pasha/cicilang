extern "C" int printf(const char *, ...);
int f(double x) { return 100; }
extern "C" int f(int x) { return x; }
template <class T> int g(T x) { return 1; }
extern "C" int g(int x) { return x; }
extern "C" int h(int x);
namespace n { extern "C" int h(int x) { return x + 1; } int h(double) { return 5; } }
int h(const char *) { return 9; }
int main() { printf("%d %d %d %d %d %d %d\n", f(1), f(1.5), g(3), g(2.5), n::h(1), n::h(1.0), h("a")); }
