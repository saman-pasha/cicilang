// a block's T x(); declares a function: the warning, and the note of what makes it a variable
#include <string>
struct S { int a; }; struct E0 {}; struct U { U(); int x; }; struct D { D() = default; int x; }; enum E { A }; template<class T> struct V { T t; };
int g();
void f() {
  S s();
  int i();
  E0 e();
  U u();
  D d();
  void v();
  extern int g();
  int *p();
  E en();
  std::string str();
  V<int> vi();
  int a = 1, b();
  bool q(), r();
  const int ci();
  auto l = [] { int k(); };
  int g();
  int h(int);
  int two() , three;
}
template<class T> void t(T x) { T y(); }
struct M { void m() { int k(); } };
int main() { t(1); if (int g2 = 1) { int w(); } }
