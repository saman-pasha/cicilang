extern "C" int printf(const char *, ...);
static int si[3] = {7, 8, 9}; static int g1 = 5; struct S { int a, b; }; static S gs; typedef int &IR;
constexpr int &sr = si[2]; constexpr int &g = g1; static constexpr int &h = g1; inline constexpr int &i = g1; constexpr const int &j = g1; constexpr S &s = gs; constexpr IR t = g1; constexpr int &&rr = static_cast<int &&>(g1);
struct K { static constexpr int &m = g1; static constexpr int *mp = &g1; }; constexpr int (&ar)[3] = si;
int main() { static constexpr int &l = g1; sr = 5; g += 1; h++; i = i * 2; s.a = 4; s = S{1, 2}; t += 100; rr++; K::m += 3; *K::mp += 1; l -= 1; ar[0] = 0; printf("%d %d %d %d %d\n", si[2], g1, j, gs.b, si[0]); return 0; }
