extern "C" int printf(const char *, ...);
namespace n { struct S { int v; operator int() const { return v; } }; enum e { a }; template <class T> int q(T) { return 9; } template <class T> int r(T *) { return 7; } template <class T> int u(const T &x) { return 6; } }
int q(int) { return 90; } int r(int) { return 70; } int r(const void *) { return 71; } int u(n::S) { return 60; } template <class T> int w(T) { return 1; } namespace n { int w(e) { return 2; } }
int main() { n::S s{5}; n::S *p = &s; printf("%d %d %d %d %d %d %d %d\n", q(s), q(n::a), r(s), r(p), u(s), u(n::a), w(n::a), w(1)); }
