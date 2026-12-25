struct P { int x, y; constexpr P(int a, int b) : x(a), y(b) {} constexpr int dot(P o) const { return x * o.x + y * o.y; } constexpr int sum() const { return x + y; } };
constexpr P ps[] = {{1, 2}, {3, 4}, {5, 6}}; constexpr P one(1, 2);
constexpr int tot() { int s = 0; for (auto &p : ps) s += p.dot(p); return s; }
template <int N> struct S { int a[N]; }; S<tot()> s; struct Q { int b[tot()]; }; enum { e = tot() }; int main() { return sizeof(s) / 4 - 91 + sizeof(Q) / 4 - 91 + e - 91; }
