extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) {} X(const X &o) : k(o.k) { printf("c%d ", k); } X np() const { return X(k + 1); } ~X() { printf("~%d ", k); } };
int main() { X x(1); printf("| %d\n", x.np().np().k); printf("| %d\n", X(5).np().k); return 0; }
