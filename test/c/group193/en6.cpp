extern "C" int printf(const char *, ...);
int h() { static const int K = 3; const int J = 7; enum { B = K, E = B * 2, F }; int v[E]; return sizeof v / sizeof(int) + B + F; } constexpr int sq(int x) { return x * x; }
template <int N> int q() { enum { W = N * 2, X }; return W + X; } int s() { enum { W = sq(4), X = sizeof(long) }; return W + X; } enum { B = 100, W, X };
int main() { printf("%d %d %d %d %d\n", h(), q<3>(), q<5>(), s(), W); }
