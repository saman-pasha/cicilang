// 1.6.214: enumerations of no name whose enumerators another scope has too, and two names of one
extern "C" int printf(const char *, ...);
typedef enum { lo = 5, hi } L; namespace a { typedef enum { lo, hi } L; int f(L l) { return l; } int g() { return hi; } } namespace b { typedef enum { lo = 10, hi, mid } L; int f(L l) { return l + 100; } int g() { return hi; } typedef struct { L l; int k[mid]; } S; }
int f(L l) { return l + 1000; } typedef enum { a0, a1 } X, Y; typedef enum { b0 } *PX, Z; int f(X) { return 1; } int gy(Y y) { return y; } int h(Z) { return 4; }
int main() { X x = a1; Y y = x; typedef enum { p0, p1 } BX, BY; BY by = p1; BX bx = by; printf("%d %d %d %d\n", f(y), gy(a1), h(b0), bx); b::S s{b::mid, {}}; printf("%d %d %d %d %d %zu\n", f(a::hi), f(b::hi), f(hi), a::g(), b::g(), sizeof(s)); switch (s.l) { case b::lo: printf("lo\n"); break; case b::mid: printf("mid\n"); break; default: break; } }
