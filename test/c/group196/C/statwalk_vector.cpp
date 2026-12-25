#include <vector>
struct R { int k; }; static const R rs[] = {{1}, {2}}; static const R *f(const std::vector<R> &v, int c) { for (const auto &o : rs) if (o.k == c) return &o; for (const auto &o : v) if (o.k == c) return &o; return nullptr; }
int main() { std::vector<R> v; v.push_back({7}); const R *p = f(v, 7); return p->k; }
