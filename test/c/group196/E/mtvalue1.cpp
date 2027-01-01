extern "C" int printf(const char *, ...);
struct J { template <class T> static T h(T x) { return x + 1; } template <class T> T n(T x) { return x + 2; } static int o(int x) { return 3; } static int o(double x) { return 4; } int f(); static int w(int x) { return 5; } template <class T> static T w(T x) { return x + 6; } int y(int x) { return 7; } template <class T> T y(T x) { return x + 8; } };
struct JD : J { int g() { int (*p)(int) = h; return p(3); } };
int J::f() { int (*p)(int) = h; long (*q)(long) = J::h; return p(1) + q(10); }
template <class T> struct K { template <class U> static U h(U x) { return x + sizeof(T); } };
using FP = int (*)(int);
FP gp = J::h;
int ap(int (*f)(int), int v) { return f(v); }
int main() { int (*w1)(int) = J::w; double (*w2)(double) = J::w; int (J::*y1)(int) = &J::y; short (J::*y2)(short) = &J::y; J jj; long (*b)(long) = JD::h;
  printf("%d %g %d %d %ld %d\n", w1(1), w2(0.5), (jj.*y1)(1), (jj.*y2)(1), b(4), JD().g());
  FP p = J::h; FP r = &J::h; double (*q)(double) = J::h; int (J::*m)(int) = &J::n; J j; short (*s)(short) = K<int>::h; p = K<char>::h; long (*tab[2])(long) = {J::h, &J::h};
  printf("%d %d %g %d %d %d %d %d %ld %d\n", gp(1), r(2), q(2.5), (j.*m)(3), s(4), p(5), J().f(), ap(J::h, 6), tab[1](7), ap(K<long>::h, 8)); }
