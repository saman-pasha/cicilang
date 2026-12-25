#include <cstdio>
#include <cstddef>
#include <string>
#include <vector>
#include <functional>
int glob = 5; int fn(int x) { return x + 1; }
enum E { A, B }; enum class F { P, Q };
namespace n { int nv = 7; struct T { int a = 1; }; }
struct Base { int bm = 3; static const int sk = 9; enum { BE = 4 }; int bf() { return 2; } };
struct D : Base {
  int *p = NULL; int *p2 = 0; int *p3 = nullptr; const char *s = "abc"; char arr[4] = "xyz"; bool b = 3; double d = 1; float f = 1.5; long l = 'a'; E e = B; F g = F::Q; E e2 = (E)1;
  int m1 = glob; int m2 = m1 + 1; int m3 = bm + sk + BE; int m4 = bf(); int m5 = fn(3); int m6 = n::nv; std::string str = "hey"; std::string s2{"x"}; std::vector<int> v = {1, 2}; std::vector<int> v2{3};
  std::function<int(int)> fnn = [](int q) { return q * 2; }; int (*fp)(int) = fn; n::T t = {}; n::T t2{4}; bool bb = p; bool b2{nullptr}; void *vp = "a" ? this : 0; int c = sizeof(int); int k = K; static const int K = 6; unsigned u = -1; const char *q = 0; int neg = -3; bool nb = !1; char ch = 'c'; long double ld = 2.5L; volatile int vi = 3;
  D(int) : p(nullptr), m1(2) {}
  D() {}
  int late = after(); int after() { return 8; }
};
struct Fw { struct In { int x = 2; } in; int y = in.x; Fw *self = this; Fw(char) : y(1) {} Fw() = default; };
int main() { D a(1), b; Fw w; std::printf("%d %d %d %d %d %d %d %s %s %d %d %d %d %d\n", a.m1, a.m2, a.m3, a.m4, a.m5, a.m6, a.k, a.str.c_str(), b.s2.c_str(), (int)b.v.size(), a.fnn(4), a.late, w.y, a.t2.a); return 0; }
