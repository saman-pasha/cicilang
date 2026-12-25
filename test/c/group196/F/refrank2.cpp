extern "C" int printf(const char *, ...);
enum E { ea }; struct C { int k; }; int f() { return 1; } int &rf() { static int i; return i; } const C cc() { return C(); }
template <class T> int g(const T &) { return 1; } template <class T> int g(T &&) { return 2; }
template <class T> int h(const T &, int) { return 1; } template <class T> int h(T &&, long) { return 2; }
template <class T> int a(const T *) { return 1; } template <class T> int a(T &&) { return 2; } template <class T, int N> int a(const T (&)[N]) { return 3; }
struct V { template <class T> V(const T &) : w(1) {} template <class T> V(T &&) : w(2) {} V(const V &) = default; int w; };
template <class T> struct Bx { int p(const T &) { return 1; } int p(T &&) { return 2; } };
int main() { int i = 0; long l = 2; const int *pi = &i; int ar[2] = {}; printf("%d%d%d%d%d%d%d%d%d\n", g(1 + i), g(f()), g(rf()), g(i++), g(++i), g(ea), g(&i), g(nullptr), g("abc")); printf("%d%d%d\n", g(cc()), g(static_cast<int &&>(i)), g((i, 3))); printf("%d%d%d\n", a(pi), a(&i), a(ar)); V v1(i), v2(3), v3(static_cast<const int &>(i)), v4 = 5; printf("%d%d%d%d\n", v1.w, v2.w, v3.w, v4.w); Bx<int> b; printf("%d%d%d\n", b.p(i), b.p(3), b.p(i + 1)); printf("%d%d\n", g(true ? i : l), g(i ? 1 : 2)); auto lam = [] {}; printf("%d%d\n", g(lam), g([] {})); }
