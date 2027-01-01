extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) { printf("+%d ", k); } X(const X &o) : k(o.k + 10) { printf("c%d ", k); } virtual int c() { return k; } int n() { return k; } ~X() { printf("-%d ", k); } }; struct N { int k; N(int k) : k(k) { printf("+%d ", k); } int n() { return k; } ~N() { printf("-%d ", k); } };
X mk(int k) { return X(k); }
int main() { X y(1); printf("| %d\n", X(5).c()); printf("| %d\n", X(5).n()); printf("| %d\n", mk(6).c()); printf("| %d\n", X(y).c()); printf("| %d\n", X(y).n()); printf("| %d\n", N(3).n()); return 0; }
