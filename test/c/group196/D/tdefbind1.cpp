struct P2 { int a; long b; }; int add(int x, long y) { return x + y; } struct Q { int m; }; int only(Q q) { return q.m; } long many(long x, int y, int z) { return x; }
template <class T> int g(T t) { auto [a, b] = t; for (auto [c, d] : { t, t }) add(c, d); if (auto [e, f] = t; e == f) return many(e, f); return add(a, b); }
template <class T> int h(T t) { auto &&[a, b] = t; return only(a) + a.m; }
template <class T> int k(T t) { return add(t); } template <int N> int l() { P2 p{ 1, 2 }; auto [a, b] = p; return many(a, b); }
template <int N> int l2() { P2 p{ 1, 2 }; auto [a, b] = p; return only(a); }
int main() { P2 p{ 1, 2 }; struct R { Q a; int b; } r{ { 3 }, 4 }; return h(r) - 6; }
