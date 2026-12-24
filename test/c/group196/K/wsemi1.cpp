struct A { int a; void f() {}; void g(); A() {}; ~A() {}; int h() const { return 1; }; enum { X }; struct B { int q() { return 1; }; }; int z;; static void s() {}; template <class T> void t(T) {}; };
void A::g() {};
int x;;
namespace n { int y; };
struct C { };;
int f() { return 1; };
extern "C" { void q(); };
int m() { ; int i = 1;; return i; }
class D { friend void ff() {}; using T = int;; operator int() { return 1; }; D &operator=(const D &) = default;; virtual void v() = 0;; };
