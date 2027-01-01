extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) {} double g() const { return k / 2.0; } X np() const { return X(k + 1); } int &r() { return k; } };
int over(int) { return 1; } char *over(long) { return 0; } template <class T> T id(T x) { return x; }
int main() { X b(5); printf("%.1f\n", ({ __typeof__(X(8).g()) q = X(8).g(); q * 2; })); double d = ({ __typeof__(b.np().g()) q = b.g(); q; }); printf("%.1f\n", d); for (__typeof__(b.g()) j = 0.5; j < 2; j++) printf("%.1f\n", j); return 0; }
