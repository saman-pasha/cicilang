struct J { template <class T> static int h(T t) { return (int)t + 1; } template <class T, class U> static T two(U u) { return (T)(u * 2); } static int pl(int x) { return x; } template <class T> int mem(T t) { return (int)t + k; } int k = 3; };
template <class T> struct B { template <class U> static T c(U u) { return (T)u; } };
namespace n { struct Q { template <class T> static T id(T t) { return t; } }; }
using FP = int (*)(int); using LP = int (*)(long); using DP = double (*)(int);
FP gp = J::h; LP gl = &J::h; DP gd = J::two;
int ap(int (*f)(char), char c) { return f(c); }
struct H { FP f = J::h; LP g; };
int main() {
  FP p = J::h; LP q = &J::h; DP d = &J::two; FP r = B<int>::c; int (*s)(int) = &n::Q::id; FP t; t = J::h; t = &J::h; int (&u)(int) = J::h; int (J::*m)(int) = &J::mem; J j;
  H h{J::h, J::h}; FP arr[2] = {J::h, J::pl};
  return p(1) + q(2) + (int)d(3) + r(4) + s(5) + t(6) + u(7) + (j.*m)(8) + ap(J::h, 9) + h.f(1) + h.g(2) + arr[0](3) + arr[1](4) + gp(5) + gl(6) + (int)gd(7) + static_cast<LP>(J::h)(8) - 119;
}
