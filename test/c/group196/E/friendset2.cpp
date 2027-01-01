extern "C" int printf(const char *, ...);
struct Out { template <class T> struct In { int n; int h() { return 1; } }; template <class T> struct Jn { int n; int h() { return 2; } }; };
struct Out2 { template <class T> struct In { int n; int h() { return 3; } template <class U> int m(U) { return 4; } friend int fr(In) { return 5; } }; };
template <class A> struct Tq { template <class T, int N> struct In { int n; In() : n(N) {} In(int) {} ~In() {} int h() { return N; } virtual int v() { return N; } static int s() { return N; } }; };
int main() { Out::In<int> a{1}; Out::Jn<int> b{1}; Out2::In<int> c{1}; Out2::In<Out> d{1}; Tq<char>::In<long, 3> e; Tq<Out>::In<Out::In<int>, 4> f(3); printf("%d %d %d %d %d %d %d %d %d %d\n", a.h(), b.h(), c.h(), d.h(), c.m('a'), fr(c), e.h(), f.h(), e.v(), f.s()); }
