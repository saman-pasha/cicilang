#include <cstdio>
struct F; 
class A { A() : k(3) {} ~A() { std::puts("~A"); } A(const A &o) : k(o.k + 1) {} A &operator=(const A &o) { k = o.k + 10; return *this; } int k; friend struct F; friend class Mk; public: int get() const { return k; } };
struct F { A a; };
class Mk { public: static int run() { A a; return a.get(); } A m; };
struct B { protected: B() : z(5) {} ~B() { std::puts("~B"); } B(const B &o) : z(o.z * 2) {} B &operator=(const B &) = default; public: int z; };
struct D : B { };
struct D2 : B { D2() {} D2(const D2 &o) : B(o) {} ~D2() {} };
class Outer { Outer() : q(7) {} int q; public: static Outer mk() { return Outer(); } };
template <class T> class Bx { Bx() : t() {} T t; template <class U> friend struct Hx; public: T g() const { return t; } };
template <class T> struct Hx { Bx<T> b; };
class Sg { Sg() = default; int n = 9; public: static Sg &the() { static Sg s; return s; } int get() const { return n; } };

int main() {
  F f; F g = f; g = f; std::printf("%d %d %d\n", f.a.get(), g.a.get(), Mk::run());
  { Mk m; Mk n = m; std::printf("%d\n", n.m.get()); }
  D d; D e = d; e = d; D2 x; D2 y = x; std::printf("%d %d %d\n", e.z, x.z, y.z);
  
  Hx<int> h; std::printf("%d %d\n", h.b.g(), Sg::the().get());
}
