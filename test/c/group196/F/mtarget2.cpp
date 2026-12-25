#include <cstdio>
#include <algorithm>
#include <functional>
struct J { template <class T> static int h(T t) { return (int)t + 1; } static int h(char) { return 900; } template <class T, class U> static T two(U u) { return (T)(u * 2); } static int pl(int x) { return x; } template <class T> int mem(T t) const { return (int)t + k; } int mem(char) { return 70; } int k = 3;
  int mine() { int (*f)(long) = h; int (J::*m)(double) const = &J::mem; return f(4) + (this->*m)(2.5); } template <class T> static bool lt(T a, T b) { return a > b; } };
struct D : J { static int via() { int (*f)(short) = h; return f(1); } };
template <class T> struct B { template <class U> static T c(U u) { return (T)u; } template <class U> T m(U u) { return (T)(u + 1); } };
template <class F> int call(F f, int x) { return f(x); }
int ap(int (*f)(char), char c) { return f(c); }
template <class T> int apt(int (*f)(T), T c) { return f(c); }
int main() {
  int (*a)(int) = J::h; int (*b)(char) = J::h; int (*c)(char) = &J::h; double (*d)(int) = &J::two; int (*e)(int) = D::h; int (*f)(double) = B<int>::c;
  std::printf("%d %d %d %g %d %d\n", a(1), b('a'), c('b'), d(3), e(4), f(5.5));
  J j; int (J::*m)(char) = &J::mem; int (J::*n)(short) const = &J::mem; float (B<float>::*o)(int) = &B<float>::m; B<float> bf;
  std::printf("%d %d %g %d %d\n", (j.*m)('x'), (j.*n)(4), (bf.*o)(1), j.mine(), D::via());
  int v[4] = {3, 1, 4, 2}; std::sort(v, v + 4, static_cast<bool (*)(int, int)>(J::lt)); std::function<int(int)> g = static_cast<int (*)(int)>(&J::h);
  std::printf("%d %d %d %d %d\n", v[0], v[3], g(8), ap(J::h, 'q'), apt<long>(J::h, 4L));
  int (*(*r)[2])(int); int (*q[2])(int) = {J::h, J::pl}; r = &q; std::printf("%d %d\n", (*r)[0](1), (*r)[1](1)); return call(J::h<int>, 3) - 4;
}
