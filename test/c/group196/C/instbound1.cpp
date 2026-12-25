// an instance's bound that a static class object's conversion function gives, the instance made in a declaration, in a body and under sizeof
extern "C" int printf(const char *, ...);
struct C { int k; constexpr C(int a) : k(a) { } constexpr operator int() const { return k; } };
template <class X> struct Q { static constexpr C w{sizeof(X)}; char b[w]; int c[int(w) / 4]; };
Q<long> q; int main() { Q<int> r; printf("%d %d %d\n", (int)sizeof(q), (int)sizeof r.b, (int)sizeof(Q<short[6]>::c)); }
