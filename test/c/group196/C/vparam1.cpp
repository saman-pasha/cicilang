// a template's value parameter whose name the file declares as an enumerator of a scoped enumeration, an object and a function: the parameter is meant in the template's body, its members and its bounds (1.6.214)
enum class D : unsigned char { N, E }; enum { K = 7 }; double W = 1.5; int *P; int V(int a) { return a + 1; }
template <class T, unsigned N> struct R { T a[N]{}; unsigned h = 0; int f() const { return 5 % N; } static constexpr unsigned v = N * 2; enum { E = N + 1 }; };
template <int W> struct S { int a[W]; int f() { switch (W) { case W: return sizeof a / sizeof *a; } return 0; } }; template <int P> int g() { int a[P] = {}; return sizeof a / sizeof *a + P % 2; }
template <int K> int h(int (&a)[K]) { return K + a[0]; } template <int V> int i() { static int t[V]; return sizeof t / sizeof *t; } template <unsigned N, unsigned M = N> int j(char (&)[N]) { char b[M]; return sizeof b; }
int main() { R<int, 3> r; int q[2] = {1, 2}; char c[6]; S<4> s; if (sizeof r.a != 12 || r.f() != 2 || r.v != 6 || r.E != 4) return 1; if (s.f() != 4 || g<5>() != 6 || h(q) != 3 || i<9>() != 9 || j(c) != 6) return 2; return D::N == D::E || W != 1.5 || P || V(1) != 2 || K != 7; }
