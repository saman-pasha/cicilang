extern "C" int printf(const char *, ...);
enum class M : char { X = 1 };
int f(M m) { enum class M : long { X = 5, Y }; M q = M::Y; switch (q) { case M::X: return 1; case M::Y: return 10 * sizeof(M) + (int)m; } return 0; }
template <class T> int t() { enum E : T { V = 1 }; return sizeof(E); }
struct S { enum E : char { S1 = 1 }; int m() { enum E : int { S2 = 2 }; E e = S2; return sizeof(e) * 10 + sizeof(S::E); } };
int main() { printf("%d %d %d %d\n", f(M::X), t<char>(), t<long>(), S().m()); auto l = [] { enum M : short { R = 3 }; M r = R; return (int)sizeof(r) + r; }; printf("%d %d\n", l(), (int)sizeof(M)); }
