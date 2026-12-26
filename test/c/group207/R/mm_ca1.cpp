struct P { int z; }; struct K { int m[2][3]; P p[2][2]; int f() const { auto &q = m; auto &w = p; int s = 0; for (auto &r : m) for (auto &x : r) s += x; for (auto &r : p) s += r[1].z; const auto &c = m; return s + q[1][1] + w[1][1].z + c[0][2] + (int)sizeof(q); } };
template <class T> int g(T &) { return 1; } template <class T> int g(const T &) { return 2; }
int main() { K k = {{{1, 2, 3}, {4, 5, 6}}, {{{1}, {2}}, {{3}, {4}}}}; const K c = k; auto &q = c.m; static_assert(__is_same(decltype(q), const int (&)[2][3]), ""); return k.f() + g(q) + q[1][2] - 71; }
