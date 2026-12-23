// the reduction
extern "C" int printf(const char *, ...);
enum E : unsigned char { A = 1, C = 3 };
int f() { enum E : long long { A = 1LL << 40, D }; E e = D; return sizeof e; }
int g() { E e = C; printf("%d %d %d\n", (int) sizeof(E), A, e); printf("%d %d\n", (int) sizeof(E), A); return 0; }
int h() { { enum E : short { Q }; printf("%d ", (int) sizeof(E)); } { enum E : int { Q2 }; printf("%d ", (int) sizeof(E)); } { enum E : long { Q3 }; printf("%d\n", (int) sizeof(E)); } return 0; }
namespace n { int k() { E e = A; enum E : char { Z = 2 }; E z = Z; return e * 100 + sizeof(e) * 10 + sizeof(z) + z; } enum E : short { A = 9 }; }
int main() { f(); g(); h(); printf("%d\n", n::k()); }
