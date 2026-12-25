// ... records and arrays of one item, whose braces stay (1.6.218)
extern "C" int printf(const char *, ...);
constexpr int sq(int x) { return x * x; }
struct P { int x, y; }; extern P a; extern int b[3]; extern struct U { int q; } u; int a0 = a.x + b[0] + u.q;
P a = {sq(3)}; int b[3] = {sq(2)}; U u{sq(5)}; P c[2] = {{sq(6)}}; union V { int i; float f; } v = {sq(7)}; struct W { P p; } w = {sq(8)}; struct X { int k[2]; int z; } x{sq(9)};
int main() { static P s = {sq(4)}; printf("%d | %d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", a0, a.x, a.y, b[0], b[1], u.q, c[0].x, c[1].x, v.i, w.p.x, w.p.y, x.k[0], x.k[1], x.z, s.x); }
