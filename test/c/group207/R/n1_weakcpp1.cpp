// C++'s `#pragma weak A = B' is a declaration of its target's type and of C++ linkage from the pragma on, or from the target's after it (1.6.218)
#include <cstdio>
#pragma weak l1 = t1
#pragma weak lv = v1
extern "C" { int t1(void) { return 1; } int v1 = 3; }
extern "C" const char *t2(const char *s, int k) { return s + k; }
int l1(int a) { return a; }
int m1(int a, int b) { return a - b; }
extern "C" int t3(int a) { return a * 3; }
#pragma weak l2 = t2
#pragma weak m1 = t3
template <class T> T g(T a) { char b[2] = { (char)a, 0 }; return *l2(b, 0); }
struct A { int m() { return l2("abc", 1)[0]; } };
int f(int a = l1());
int f(int a) { return a; }
int w = 5;
#pragma weak lw = w
int main() {
  const char *(*p)(const char *, int) = l2;
  lw = 6;
  std::printf("%d %d %d %d %d %d %d %d\n", l1(), l1(7), lv, f(), ::l1(), A().m(), p("a", 0)[0], g(98));
  std::printf("%d %d %d\n", m1(5), m1(5, 1), w);
  return 0;
}
