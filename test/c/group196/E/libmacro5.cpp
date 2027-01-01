#include <cstdio>
namespace n { struct A { int v; }; void print(const A &a) { std::printf("n%d ", a.v); } struct D : A { }; A mk() { return A{7}; } }
struct A { int v; };
template <class T> struct H { typedef T type; };
struct B { int k = 3; void print(int x) { std::printf("B%d ", x + k); } };
struct E : H<B>::type { void go() { print(4); } };
template <class T> struct F : H<T>::type { void go() { this->print(5); } };
int main() {
  E e; e.go(); F<B> f; f.go();
  n::A a{1}; auto &r = a; print(r); const auto &cr = a; print(cr);
  n::D d; d.v = 2; print(d); print(n::mk());
  std::printf("\n"); return 0;
}
