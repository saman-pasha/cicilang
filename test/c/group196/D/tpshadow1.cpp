template <class T> struct A { int T; };
template <class T> struct B { typedef int T; };
template <int N> struct C { int N; };
template <class T> struct D { void T(); };
template <class T> void f(T a) { int T = 1; }
template <class T> void g(int T) { }
template <class T> struct E { void h() { int T; } };
template <class T, class T> struct F { };
template <class T> struct G { template <class T> void m(); };
template <class T> struct T { };
int main() { }
