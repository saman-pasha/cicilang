// what a reference to a scalar's value takes still
#include <cstdio>
#include <cstddef>
#include <string>
#include <vector>
#include <algorithm>
enum E { e0, e1 = 4 }; enum class S : int { a = 7 }; struct C { int v; operator int() const { return v; } operator const char *() const { return "conv"; } };
struct Bs { int b = 1; }; struct Dr : Bs { int d = 2; };
int i1(const int &x) { return x; } int b1(const bool &b) { return b; } int d1(double &&d) { return (int) (d * 2); } const char *s1(const char *const &s) { return s ? s : "null"; } int v1(void *const &v) { return v != nullptr; } int v2(const void *const &v) { return v != nullptr; }
int p1(Bs *const &p) { return p->b; } int f1(int (*const &f)(int)) { return f(3); } int n1(const std::nullptr_t &) { return 9; } int u1(const unsigned char &c) { return c; } int l1(const long &l) { return (int) l; } int e2(const E &e) { return e; }
int tw(int x) { return 2 * x; } int over(const int &) { return 1; } int over(int *const &) { return 2; } int over(const char *const &) { return 3; } template <class T> T mx(const T &a, const T &b) { return a < b ? b : a; }
struct M { int a; const char *s; M(const int &x, const char *const &y) : a(x), s(y) {} int g(const int &x) const { return a + x; } int g(const char *const &y) const { return y[0]; } M &operator+=(const int &x) { a += x; return *this; } };
int main() { int i = 5; long l = 6; short h = 7; char ar[] = "arr"; int *p = &i; Dr d; C c{8}; const int &r1 = l; const int &r2 = c; const char *const &r3 = c; const char *const &r4 = ar; const bool &r5 = p; const double &r6 = 'a'; void *const &r7 = p; const long &r8 = e1; int &&r9 = 2.5; const char *const &ra = nullptr; const char *const &rb = 0; Bs *const &rc = &d; const S &rd = S::a;
  printf("%d %d %s %s %d %g %d %ld %d %d %d %d %d\n", r1, r2, r3, r4, r5, r6, r7 == p, r8, r9, ra == nullptr, rb == nullptr, rc->b, (int) rd);
  printf("%d %d %d %d %d %d\n", i1(l), i1(h), i1('b'), i1(e1), i1(c), i1(true)); printf("%d %d %d\n", b1(p), b1(ar), b1(0.5)); printf("%d %s %s %s %s\n", d1(3), s1("lit"), s1(ar), s1(nullptr), s1(0)); printf("%d %d %d %d\n", v1(p), v1(&d), v2("x"), v2(ar)); printf("%d %d %d %d %d\n", p1(&d), f1(tw), f1(&tw), f1([](int x) { return x + 1; }), n1(nullptr));
  printf("%d %d %d\n", u1(300), l1(7), e2(e1)); printf("%d %d %d %d\n", over(1), over(p), over("s"), over(l)); printf("%d %g\n", mx(1, 2), mx<double>(1, 2.5)); M m(l, ar); m += h; m += 'a'; printf("%d %s %d %d\n", m.a, m.s, m.g(1), m.g("A")); std::vector<const char *> v; v.push_back("q"); v.push_back(ar); std::vector<int> w{1, 2}; w.push_back(l); w.push_back('c'); w.insert(w.begin(), h); printf("%zu %zu %d %d\n", v.size(), w.size(), w[0], (int) std::count(w.begin(), w.end(), 99L)); std::string s = "a"; s += 'b'; s.push_back(99); printf("%s %d\n", s.c_str(), std::max<int>(3, h)); return 0; }
