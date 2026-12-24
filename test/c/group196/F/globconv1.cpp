extern "C" int printf(const char *, ...);
struct Q { template <class U> operator U() const { return 9; } }; int g = Q{}; int g2 = Q(); int g3(Q{}); long g5 = static_cast<long>(Q{}); int g6 = (Q{}); int g7 = {Q{}}; 
struct V { operator int() const { return 8; } }; int v = V{}; int v2 = V(); int v3(V{}); int v4{V{}};
struct W { int k = 3; operator int() const { return k; } }; int w = W{}; int w2 = W(); int w3(W{5}); double w4 = W{6};
int main() { printf("%d %d %d %ld %d %d\n", g, g2, g3, g5, g6, g7); printf("%d %d %d %d\n", v, v2, v3, v4); printf("%d %d %d %g\n", w, w2, w3, w4); }
