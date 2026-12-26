int g(int); int gl; int gr(const int &);
constexpr int f0(int t) { return g(t); }
constexpr int f1(int t) { return g(gl); }
constexpr int f2(const int &t) { return g(t); }
constexpr int f3(int t) { return gr(t); }
struct S { int k; constexpr int f4() const { return g(k); } };
struct Q { int v; int g(int) const; }; constexpr int f5(Q s, int t) { return s.g(t); }
constexpr int h(int k) { return k; } constexpr int f6(int t) { return g(h(t)); }
constexpr int f8(int t) { return g(t - 1); }
int g2(int, int); constexpr int f9(int t) { return g2(t, g(1)); }
constexpr int fa(int t) { return g2(gl, t); } constexpr int fb(int t) { return g(gr(gl)); }
static_assert(g(gl) == 1, "");
static_assert(gr(gl) == 1, "");
 constexpr int fc() { return g(1); }
