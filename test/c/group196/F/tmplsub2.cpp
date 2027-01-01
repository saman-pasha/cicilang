extern "C" int printf(const char *, ...);
struct H { typedef int type; }; struct N { };
namespace n {
template <class T> typename T::type f(T a) { return 10; } int f(int) { return 1; }
template <class T> int g(T a, typename T::type b = 0) { return 20; } int g(long) { return 2; }
template <class T, class U = typename T::type> int h(T a) { return 30; } int h(int) { return 3; } int h(N) { return 4; }
template <class T> int p(T a) { return sizeof(typename T::type); } int p(int) { return 7; }
}
int main() { int f = n::f(3); int g = n::g(3); int h = n::h(3); { int f = n::f(H()); int h = n::h(H()); printf("%d %d %d\n", f, h, n::h(N())); } printf("%d %d %d %d %d\n", f, g, h, n::g(H()), n::p(4)); H x; { int g = n::g(x); int f = n::f(sizeof f); printf("%d %d\n", g, f); } }
