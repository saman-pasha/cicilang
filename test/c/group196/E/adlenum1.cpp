extern "C" int printf(const char *, ...);
namespace n { struct S {}; enum e { a }; enum class c { x }; int f(S) { return 1; } int g(e) { return 1; } int h(e, int) { return 3; } int k(c) { return 4; } int m(const S &) { return 8; } template <class T> int q(T) { return 9; } }
int f(int) { return 2; } int g(int) { return 20; } int h(n::e, long) { return 30; } int k(int) { return 40; } int m(int) { return 80; } int q(int) { return 90; }
int main() { n::S s; printf("%d %d %d %d %d %d %d %d %d\n", f(s), g(n::a), h(n::a, 1), h(n::a, 1L), k(n::c::x), m(s), (g)(n::a), q(n::a), g(1)); }
