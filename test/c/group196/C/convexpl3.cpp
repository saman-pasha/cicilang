extern "C" int printf(const char *, ...);
struct S { int k; constexpr explicit operator int() const { return k; } constexpr explicit operator bool() const { return k > 0; } };
struct E1 { enum K { A, B }; K k; explicit operator K() const { return k; } };
struct P { int *p; explicit operator int *() const { return p; } explicit operator const char *() const { return "x"; } };
struct M { int i; bool b; constexpr M(S s) : i(s), b(s) {} };
constexpr S cs{5}; constexpr int ci(cs); constexpr int ci2{cs}; constexpr M cm(cs); static_assert(cm.i == 5 && cm.b); int gi(cs); static int gs{S{9}}; bool gb(cs);
struct D : S { }; 
struct N { int a[2]; int z; N(S s, D d) : a{int(s), 2}, z(d) {} };
int f(S s) { static int k(s); static int j{s}; return k + j; }
int main() {
    S s{3}; const int c(s); const int c2{s}; bool b(s), b2{s}; E1 e{E1::B}; E1::K k(e); int v = 7; P p{&v}; const int *cp(p); int *q{p}; const char *t(p); D d{}; d.k = 8; int di(d); N n(s, d); if (s) ++v; if (!s) --v; bool r = !!s && s; auto *np = new bool(s); int *nq = new int{s};
    printf("%d %d %d %d %d %d %d %s %d %d %d %d %d %d %d\n", c, c2, b, b2, k, *cp, *q, t, di, n.a[0], n.z, v, r, *np, *nq); printf("%d %d %d %d %d %d\n", gi, gs, gb, f(s), ci, ci2); int w = static_cast<int>(s) + (int)d + int(s) + int{s}; printf("%d\n", w); switch (int(s)) { case 3: printf("three\n"); } delete np; delete nq;
}
