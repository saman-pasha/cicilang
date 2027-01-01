extern "C" int printf(const char *, ...);
union V1 { int i; struct { unsigned char lo, hi; }; }; union V2 { int i; struct { unsigned char lo, hi; }; V2(int x) : i(x) {} }; union V3 { int i; struct { unsigned char lo, hi; } s; V3(int x) : i(x) {} };
struct S4 { union { int i; struct { unsigned char lo, hi; }; }; S4(int x) : i(x) {} }; union V5 { int i; struct { unsigned char lo, hi; }; int get() const { return hi; } };
int main() { V1 a{0x0201}; V2 b(0x0201); V3 c(0x0201); S4 d(0x0201); V5 e{0x0201}; printf("%d %d %d %d %d %d\n", a.hi, b.hi, c.s.hi, d.hi, e.hi, e.get()); printf("%zu %zu %d %d\n", sizeof(V2), sizeof(S4), (int)(&b.hi - &b.lo), (int)(&d.hi - &d.lo)); }
