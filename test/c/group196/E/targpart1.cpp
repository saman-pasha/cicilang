// a pointer or a reference template argument to a part of an object, below C++20 (1.6.219)
template <const int *P> int pf() { return *P; } template <const int &R> int rf() { return R; } constexpr int g[4] = {1, 2, 3, 4}; constexpr int h = 5; constexpr const int &hr = h; struct S { int a, b; }; constexpr S s{1, 2}; template <int S::*M> int mf() { return s.*M; }
int main() { pf<&h>(); pf<g>(); pf<&g[0]>(); pf<&g[3]>(); pf<g + 1>(); pf<&s.a>(); rf<h>(); rf<hr>(); rf<g[2]>(); rf<s.b>(); mf<&S::b>(); }
struct S5 { int a, b[2]; }; constexpr S5 s5{1, {2, 3}}; template <const int *P> struct A { int v = *P; }; template <const int &R> struct B { int v = R; }; template <const char *C> struct D {}; template <const int *P> constexpr int vt = *P; constexpr char ch[] = "ab"; extern int e;  template <int *P> struct Ei {};
A<&g[3]> a2;
A<g + 2> a3;
A<s5.b> b3;
A<&s5.b[1]> b4;
D<ch + 1> d2;
D<"ab"> d3;
