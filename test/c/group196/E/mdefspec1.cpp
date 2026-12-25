extern "C" int printf(const char *, ...);
template<class X> struct A { struct N { int k; int f() { return 1; } }; enum class E : int; template<class T> struct M { int f() { return 2; } }; template<class T> int g(T) { return 3; } static int s; int h() { return 4; } struct D; };
template<> struct A<char>::N { int j[4]; int f() { return 11; } }; 
template<> template<class T> struct A<char>::M { int f() { return 12; } };
template<> template<class T> int A<char>::g(T) { return 13; }
template<> int A<char>::s = 5; template<class X> int A<X>::s = 6; template<> int A<char>::h() { return 14; } template<class X> struct A<X>::D { X x; int f() { return 7; } }; template<> struct A<char>::D { int f() { return 17; } };
int main() { A<int>::N n; A<char>::N m; printf("%d %d %d\n", n.f(), m.f(), (int)sizeof(m)); A<int>::M<int> a; A<char>::M<int> b; printf("%d %d\n", a.f(), b.f()); A<int> c; A<char> d; printf("%d %d %d %d %d %d\n", c.g(1), d.g(1), c.s, d.s, c.h(), d.h()); A<int>::D e; A<char>::D f; printf("%d %d\n", e.f(), f.f()); }
