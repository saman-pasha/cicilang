// ... an inconsistent override, in instances, over several levels of bases, in local and nested classes (1.6.214)
namespace b1 {
template <class T> struct A { virtual void f(); const T c; int &r; };
A<int> *p; A<int> a(*p);
}
namespace b2 {
template <class T> struct A { virtual void f(); virtual void g(T); };
template <class T> struct B : A<T> { void f() override;
 void g(T); void g(int, int); };
B<int> b;
}
namespace b3 {
struct A { virtual void f(); virtual void g(); virtual ~A(); };
struct B : A { void f() override;
 void g();
 ~B(); };
struct C : B { virtual void g(); void f() override; };
struct D : B { void g() final; void f() override; };
struct E : B { void g(); void f() final; };
}
namespace b4 {
struct A { virtual void f(); };
struct A2 { virtual void g(); virtual void f(); };
struct B : A, A2 { void f(); void g() override; };
}
namespace b5 {
struct A { virtual void f(int); };
struct B : A { void f(int x) override { int y = 1.5; }
 void g(int x) { int z = 2.5; } };
struct C : A { void h() { int z = 2.5; }
 void f(int k); ~C() override; };
}
namespace b6 {
void q() { struct A { virtual void f(); virtual void g(); }; struct B : A { void f() override; void g(); const int c; }; }
}
namespace b7 {
struct O { struct A { virtual void f(); virtual void g(); }; struct B : A { void f() override; void g(); int &c; }; };
}
namespace b8 {
struct A { virtual void f(); virtual void g(); };
struct B : A { static void f(int); void f() override { } void g() { } template <class T> void g(T); B() { } int &r; };
}
namespace b9 {
struct A { virtual int f(); };
struct B : virtual A { int f() override; int k; };
struct C : B { int f(); void m() const; int &z; int w; };
}
#include <exception>
struct E : std::exception { const char *what() const noexcept { return "e"; } virtual void g(); };
struct F : E { const char *what() const noexcept override; void g(); };
