extern "C" int printf(const char *, ...);
template <class T> struct W { T *t; int n; W() : t(nullptr), n(1) {} W(const W &o) : t(o.t), n(o.n + 10) { } };
template <class T> int j(W<T> p, T *v) { return 1; }
int j(W<int> p, double d) { return p.n + (int) d; }
template <class T> T mx(const T &a, const T &b) { return a < b ? b : a; }
const char *mx(const char *a, const char *b) { return a[0] < b[0] ? b : a; }
namespace n { template <class T> int g(W<T> p, T v) { return 5; } int g(W<char> p, long v) { return p.n * 2; } }
int j(...) { return 7; }
int main() { W<int> w; W<char> c; int x = 3; printf("%d %d %d %d\n", j(w, 2.5), j(w, &x), j(4, 2.5), j(1, 2)); printf("%s %d %d %d\n", mx("ab", "cd"), mx(1, 2), n::g(c, 3), n::g(c, 'a')); return 0; }
