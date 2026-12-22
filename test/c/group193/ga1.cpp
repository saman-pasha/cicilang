extern "C" int printf(const char *, ...);
struct P { int x, y; P(int a, int b) : x(a), y(b) {} P() : x(-1), y(-2) {} }; struct D { int v; D(int k) : v(k) { printf("+%d ", v); } D() : v(0) { printf("+z "); } ~D() { printf("-%d ", v); } };
P g[2][2] = {{P(1, 2), P(3, 4)}, {P(5, 6), P(7, 8)}}; P h[2][3] = {{{1, 2}, {3, 4}}, {P(5, 6)}}; P z[2][2]; D d[2][2] = {{1, 2}, {D(3), 4}}; static D e[2][1][2] = {{{5, 6}}}; P el[2][2] = {P(1, 1), P(2, 2), P(3, 3)}; P u[][2] = {{P(9, 9)}, {P(8, 8), P(7, 7)}};
namespace n { P g[2][2] = {{P(11, 12)}}; int s() { return g[0][0].x + ::g[1][1].x; } }
int f(P g) { return g.x; }
int main() { P l[2][2] = {{P(1, 2)}, {P(3, 4)}}; printf("%d %d %d %d %d\n", g[1][1].y, h[0][1].y, h[0][2].x, h[1][0].x, h[1][1].y); printf("%d %d %d %d %d\n", z[1][1].x, el[0][1].x, el[1][0].x, el[1][1].x, (int)(sizeof u / sizeof u[0])); printf("%d %d %d %d %d\n", u[0][1].y, u[1][1].x, n::s(), f(g[0][1]), l[1][0].y); { int g = 4; printf("%d\n", g); } }
