#include <cstdio>
#include <functional>
#include <string>
struct D { int v; D(int x) : v(x) { std::printf("+%d ", v); } ~D() { std::printf("-%d ", v); } int up() { return ++v; } };
int glob = 7;
int &pick() { return glob; }
inline int cnt() { static int c; auto l = [] { return ++c; }; int (*p)() = l; return p() + l(); }
struct S { int f = 3; int m() { static D d(10); static int &r = pick(); auto l = [this] { return d.up() + r + f; }; return l(); } S() { static int made; [] { made++; }(); auto g = []() { return made; }; std::printf("made %d ", g()); } };
template <class T> T acc(T x) { static T sum; auto g = [](auto y) { sum += y; return sum; }; g(1); return g(x); }
int rec(int n) { static std::function<int(int)> f; f = [](int k) { return k < 2 ? 1 : k * f(k - 1); }; return f(n); }
int two() { int s = 0; { static int n = 1; auto l = [] { return n++; }; s += l(); s += l(); } { static int n = 10; auto l = [] { return n++; }; s += l(); s += l(); } return s; }
int tl() { thread_local int t = 5; auto l = [] { return ++t; }; return l() + l(); }
int main() { std::printf("%d %d\n", cnt(), cnt()); S s, s2; std::printf("| %d\n", s.m()); std::printf("%d %d %d\n", s2.m(), glob, (int)acc(2.5) + acc(3)); std::printf("%d %d %d\n", rec(5), two(), two());
  std::printf("%d\n", tl()); static std::string names[2] = {"ab", "cde"}; auto len = [](int i) { return (int)names[i].size(); }; std::printf("%d %d\n", len(0), len(1)); static const char *const tab[] = {"x", "yy"}; auto t = [](int i) { return tab[i]; }; std::printf("%s\n", t(1));
  static int k = 3; auto outer = [] { static int k2 = k; auto in = [] { return k2++ + k; }; return in() + in(); }; std::printf("%d %d\n", outer(), outer()); static int w = 4; auto sh = [](int w) { return w; }; auto sh2 = [w = w + 1] { return w; }; std::printf("%d %d %d\n", sh(1), sh2(), (int)sizeof sh2);
  static struct { int a, b; } an = {1, 2}; auto z = [] { an.a += 5; return an.a + an.b; }; std::printf("%d %d\n", z(), an.a); for (static int q = 0; q < 3;) { [] { q++; }(); std::printf("q "); } std::printf("\n"); return 0; }
