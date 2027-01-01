// GNU'S CASE RANGES IN C++ WHOSE BOUNDS THE DESUGARING FOLDS (1.6.83; 1.6.79's copy YA6): a constexpr function's call, a
// template's static member and a sum of sizeofs, each bound folded before the lowering sees it
#include <cstdio>
constexpr int sq(int x) { return x * x; }
template <int N> struct T { static constexpr int v = N; };
int pick(int v) { switch (v) { case sq(1) ... sq(2): return 1; case T<5>::v ... T<7>::v: return 2; case sizeof(short) + 7 ... sizeof(int) + 7: return 3; default: return 0; } }
int main() { std::printf("%d %d %d %d\n", pick(3), pick(6), pick(10), pick(12)); return 0; }
