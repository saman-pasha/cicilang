#include <cstdio>
struct Eb { int v; explicit operator bool() const { return v > 1; } };
struct Ci { int v; operator int() const { return v; } };
struct Cp { const char *p; operator const char *() const { return p; } };
struct Tc { int v; template <class T> operator T() const { return T(v); } };
struct Db : Eb { };
struct Nt { int v; bool operator!() const { return v == 7; } };
struct An { int v; }; bool operator&&(const An &a, const An &b) { return a.v && b.v; }
template <class T> int truth(const T &t) { if (t) return 1; return 0; }
int main() {
    Eb e{2}; Ci c{0}; Cp p{nullptr}; Db d; d.v = 1; Nt n{7}; An a{1}, b{0};
    printf("%d %d %d %d\n", truth(e), truth(c), truth(p), truth(d));
    printf("%d %d %d %d\n", !e, !c, !p, !d);
    printf("%d %d %d\n", e && c, e || c, c ? 1 : 2);
    printf("%d %d %d\n", !n, a && b, a && a);
    Tc t{3}; bool tb = t; printf("%d\n", tb);
    int k = 0; while (c) ++k; for (; e; e.v--) ++k; do ++k; while (d); printf("%d\n", k);
    auto l = [] { return 1; }; if (e && !c && l()) printf("in\n");
}
struct Mb { int v; Mb operator&&(const Mb &o) const { return Mb{v * o.v}; } int operator||(int k) const { return v + k; } };
int more() { Mb a{3}, b{4}; return (a && b).v + (a || 5); }
int probe = printf("%d\n", more());
