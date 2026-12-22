extern "C" int printf(const char *, ...);
enum E : unsigned char { A = 1, C = 3 };
int f() { enum E : long long { A = 1LL << 40, D }; E e = D; printf("%d %d %d\n", (int)sizeof(E), (int)(A >> 38), (int)(e >> 38)); return sizeof e; }
int g() { E e = C; printf("%d %d %d\n", (int)sizeof(E), A, e); for (int i = 0; i < 2; i++) { enum E : short { A = 7 }; E x = A; printf("%d %d\n", (int)sizeof x, x + i); } printf("%d %d\n", (int)sizeof(E), A); return 0; }
int h() { { enum E : short { Q }; printf("%d ", (int)sizeof(E)); } { enum E : int { Q2 }; printf("%d ", (int)sizeof(E)); } { enum E : long { Q3 }; printf("%d\n", (int)sizeof(E)); } return 0; }
namespace n { enum E : short { A = 9 }; int k() { E e = A; enum E : char { Z = 2 }; E z = Z; return e * 100 + sizeof(e) * 10 + sizeof(z) + z; } }
int main() { f(); g(); h(); printf("%d\n", n::k()); }
