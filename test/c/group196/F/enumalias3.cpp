extern "C" int printf(const char *, ...);
namespace a { namespace p { enum class K : unsigned char { a, b, none }; } namespace q { enum class K : unsigned char { c, none }; enum U { u0 = 7, none }; } }
struct C { using Q = a::q::K; int a[(int)Q::none + 1]; enum { r = (int)Q::none }; int b : (int)Q::none + 1; static_assert((int)Q::none == 1); };
using G = a::q::K; int ga[(int)G::none + 3]; enum { gr = (int)G::none + 100 }; template <int N> struct I { static constexpr int v = N; };
struct D { enum class E { x = 3, none }; using F = E; static constexpr int v = (int)F::none; }; static const int dv = (int)D::F::none;
int main() { using L = a::q::K; int la[(int)L::none + 4]; enum { lr = (int)L::none + 200 }; switch (1) { case (int)L::none: printf("case\n"); } printf("%d %d %d %d\n", (int)sizeof(C::a), C::r, (int)sizeof ga, gr); printf("%d %d %d %d %d\n", (int)sizeof la, lr, I<(int)L::none>::v, I<(int)C::Q::none>::v, dv + D::v); return 0; }
