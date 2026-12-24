#include <cstdio>
#include <utility>
namespace n { int g = 5; int f(int a) { return a + 100; } struct z { int v; }; int h(z a) { return a.v; } struct mk { int q; mk(int a) : q(a + 1) {} }; template <class T> T tf(T a) { return a * 3; } int over(int, int) { return 2; } }
struct Two {
  int a, b; int g = 1;
  void swap(Two &o) { using std::swap; swap(b, o.b); swap(a, o.a); }
  int f(int x) { return x; }
  int h() { return 7; }
  int t1() { int r = f(1); { using n::f; r += f(1); } return r + f(1); }
  int t2() { using n::g; return g + this->g; }
  int t3() { using n::h; return h(n::z{4}); }
  int t4() { using n::f; auto l = [this](int k) { return f(k) + b; }; return l(2); }
  int mk(int) { return 0; }
  int t5() { using n::mk; return mk(8).q; }
  int tf(int, int) { return 0; }
  int t6() { using n::tf; return tf(4) + tf<int>(1); }
  int over(int) { return 1; }
  int t7() { using n::over; return over(1, 2) + this->over(3); }
  static int sf(int k) { using n::f; return f(k); }
  template <class T> int t8(T x) { using std::swap; T y = 9; swap(x, y); return x + h() + f(0); }
};
struct Der : Two { int t9() { using n::f; return f(1) + Two::f(1); } };
int main() {
  Two a{1, 2}, b{3, 4}; a.swap(b);
  printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", a.a, b.b, a.t1(), a.t2(), a.t3(), a.t4(), a.t5(), a.t6(), a.t7(), Two::sf(1), a.t8(3), Der().t9(), a.t8(2L) > 0);
}
