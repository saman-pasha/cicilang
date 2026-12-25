namespace n { struct A { struct N { int k; }; A(); ~A(); int m(int); A &operator+=(int); A &operator()(int); operator int(); template <class T> void t(); static N s; }; struct B {}; }
n::A::A() { N x; int *p = x; }
n::A::~A() { N x; int *p = x; B b; b = 1; }
int n::A::m(int) { N x; int *p = x; B b = 1; return 0; }
n::A &n::A::operator+=(int) { N x; int *p = x; B b = 1; return *this; }
n::A &n::A::operator()(int) { N x; int *p = x; B b = 1; return *this; }
n::A::operator int() { N x; int *p = x; B b = 1; return 1; }
struct W : n::A { void m() { N x; int *p = x; n::A a; p = a; } };
namespace n { void g(A &a, n::A &b, A::N &c) { int *p = a; p = b; p = c; } namespace m { struct C {}; void h(A a, C c) { int *p = a; p = c; } } }
namespace n { inline namespace v1 { struct Q {}; void h(Q q) { int *p = q; p = q; } } namespace { struct Z {}; void h(Z q) { int *p = q; p = q; } } }
