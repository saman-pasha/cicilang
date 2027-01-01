extern "C" int printf(const char *, ...);
struct Pt { int x, y; constexpr Pt(int a, int b) : x(a), y(b) {} constexpr Pt operator+(Pt o) const { return Pt(x + o.x, y + o.y); } };
constexpr Pt org{1, 2}; constexpr Pt far = org + Pt(3, 4); static_assert(far.x == 4);
Pt a(1, 2), b = a + org, c{3, 4}, d = {5, 6}, *e = &a, f[2] = {{1, 2}, {3, 4}};
constexpr Pt mk(Pt a, const Pt &b) { return Pt(a.x + b.x, 1); }
constexpr Pt k1 = mk(org, Pt(3, 4)), k2 = Pt(3, 4) + org; static_assert(k1.x == 4 && k2.y == 6); Pt k3 = org + Pt(3, 4), k4 = mk(k3, Pt(a.x, 2));
int main() { printf("%d %d\n", k3.y, k4.x); Pt g(1, 2), h = g + far, i{h}, *j = &i; printf("%d %d %d %d %d %d %d\n", far.y, b.x, c.y, d.x, e->y, f[1].x, j->y); }
