extern "C" int printf(const char *, ...);
template <class T> concept Big = sizeof(T) > 4; struct F { int foo() const { return 5; } }; struct G { int k; };
void show(auto const &x) requires Big<decltype(+x)> { printf("big\n"); } void show(auto const &) { printf("other\n"); }
template <class T> int f(T) requires Big<T> { return 1; } template <class T> int f(T) requires (!Big<T>) { return 2; } template <class T> int f(T) requires Big<T> && (sizeof(T) == 8) { return 3; }
template <class T> int g(T) { return 1; } template <Big T> int g(T) { return 2; } template <class T> requires (sizeof(T) == 2) int g(T) { return 3; }
template <class T> int h(const T &x) requires requires { x.foo(); } { return x.foo(); } template <class T> int h(const T &x) requires requires { x.k; } { return x.k; }
template <class T, class U> int s(T a, U b) requires (sizeof(a) > sizeof(b)) { return 1; } template <class T, class U> int s(T a, U b) requires (sizeof(a) <= sizeof(b)) { return 2; }
int pick(auto x, auto y) requires (sizeof(x) == sizeof(y)) { return 7; } int pick(auto x, auto y) requires (sizeof(x) < sizeof(y)) { return 8; }
int main() { show(1.0); show('c'); printf("%d %d %d\n", f(1), f('c'), f(2.0)); printf("%d %d %d\n", g(1), g(2.0), g(short(1))); F a; G b{ 3 }; printf("%d %d %d %d\n", h(a), h(b), s(1, 'c'), s('c', 1)); printf("%d %d\n", pick(1, 2), pick('a', 2)); auto l = [](auto x) requires requires { x.foo(); } { return x.foo(); }; printf("%d\n", l(a)); }
