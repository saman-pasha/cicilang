extern "C" int printf(const char *, ...);
template <class T> struct Vec { T d[4]; int n; Vec() : n(0) {} Vec(int k) : n(k) {} int size() const { return n; } }; struct Opt { Vec<int> v = 3; int n = (int)v.size() + 1; int m = v.n; };
struct Pl { int q[2]; int sz() const { return 2; } }; struct O2 { Pl p; int k = p.sz(); }; Opt g{}; O2 h{};
int main() { Opt l{}; O2 o{}; Opt l2{5}; printf("%d %d %d %d %d %d %d\n", l.n, l.m, o.k, g.n, g.m, h.k, l2.n); }
