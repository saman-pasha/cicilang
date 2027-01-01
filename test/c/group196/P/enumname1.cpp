// an enumerator's name that another thing of the program has too, and names of constants that two namespaces have
#include <cstdio>
namespace n1 { enum { X = 1, Y = 2 }; constexpr int K = 4; }
namespace n2 { constexpr int T = 3; enum class m { A, B, C }; }
int X = 5;
enum tagged { P1, P2 = P1 + 4, P3 };
const int &rx = X;
const int &rp = P3;
const int &ry = n1::Y;
int table[n1::K + n2::T + P2];
template <int I> struct box { int v[I]; };
box<P3> b;
constexpr double G = 0.25;
float s{G}, r{G * 2};
int main() {
    X = 7;
    std::printf("%d %d %d %zu %zu %g %g\n", rx, rp, ry, sizeof table / sizeof table[0], sizeof b.v / sizeof b.v[0], s, r);
    return 0;
}
