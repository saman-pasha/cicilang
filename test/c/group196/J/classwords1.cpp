// the words of a class where it is complete: members that no constructor makes, an override with no mark (1.6.214)
namespace a1 {
struct A { int x; private: int &r; const int c; };
}
namespace a2 {
class A { const int c; int *const p; const float f = 1; const int a[2]; };
}
namespace a3 {
struct A { virtual void f(); const int c; };
A a;
}
namespace a4 {
struct A { virtual void f(); static const int c; int &r; A(); };
}
namespace a5 {
struct B { int x; };
struct A : B { const int c; };
struct C : private B { const int c; int &q; };
}
namespace a6 {
template <class T> struct A { virtual void f(); const T c; int &r; };
A<int> *p; A<int> a(*p);
}
namespace a7 {
struct A { virtual void f(); const int c; A() = default; };
}
namespace a8 {
struct A { virtual void f(); const int c; }; struct B : A { };
}
namespace a9 {
namespace n { struct A { virtual void f(); const int c; }; }
}
