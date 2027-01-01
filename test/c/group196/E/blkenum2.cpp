// ... each form of it, one of a name each (1.6.219)
extern "C" int printf(const char *, ...); constexpr int g = 3; constexpr int two(int i) { return i * 2; } struct P { int x; };
struct A { int f() { constexpr int k = 2; enum { A1 = k, A2 = A1 + k, A3 }; return A1 * 100 + A2 * 10 + A3; } };
struct B { int f() { const int k = 2; enum E1 { B1 = k + 1, B2 = two(k), B3 = B2 + 1 }; E1 e = B3; return B1 * 100 + B2 * 10 + e; } };
struct C { int f() { constexpr P p{4}; enum E2 : char { C1 = p.x, C2 }; return C1 * 100 + C2 * 10 + sizeof(E2); } };
struct D { int f() { constexpr const int *q = &g; enum class E3 { D1 = *q, D2 }; return (int)E3::D1 * 10 + (int)E3::D2; } };
struct E { int f() { constexpr int k = 5; enum { E1 = k } e = E1; return e; } };
int ff() { constexpr int k = 5; auto l = [] { constexpr int m = 7; enum { F1 = m, F2 = two(m) }; return F1 * 100 + F2; }; enum { F3 = k }; return l() + F3; }
template <int N> int ft() { constexpr int k = N; enum { G1 = k, G2 = N + k }; return G1 * 100 + G2; }
int main() { printf("%d %d %d %d %d %d %d %d\n", A().f(), B().f(), C().f(), D().f(), E().f(), ff(), ft<2>(), ft<3>()); }
