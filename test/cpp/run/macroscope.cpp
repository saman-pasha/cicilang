// the global macros beside a class's names: two classes of one bare name, their members defined out of them too, a
// dependent base, a namespace's function by its argument's namespace and a data member declared further down (1.6.74)
#include <cstdio>
namespace a { struct S { void print(int) {} void f() { print(1); } }; }
namespace b { struct S { void g() { print("b {}\n", 2); } }; }
namespace a { struct T { void print(int) {} void f(); }; }
namespace b { struct T { void g(); }; }
void a::T::f() { print(1); }
void b::T::g() { print("t {}\n", 9); }
struct O { struct S { void print(int) {} }; };
struct Q { struct S { void g() { print("q {}\n", 6); } }; };
template <class T> struct B { void print(int) {} };
template <class T> struct D : B<T> { void f() { print("d {}\n", 5); } };
namespace n { struct X { int v; }; void println(X x) { std::printf("X %d\n", x.v); } }
class Box {
public:
  void show() const { println("{} {} {} {}", k, w, this->s, c); }
  void twice();
private:
  int k = 3;
  double w{1.5};
  const char *s = "box";
  char c = 'q';
};
void Box::twice() { println("{}", k * 2); }
int main() {
  b::S bs; bs.g();
  b::T bt; bt.g();
  Q::S qs; qs.g();
  D<int> dd; dd.f();
  println(n::X{4});
  n::X x{7}; println(x);
  Box bx; bx.show(); bx.twice();
  return 0;
}
