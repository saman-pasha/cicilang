#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct V { const vector<int> &r; int n; };
struct W { vector<int> &r; W(vector<int> &v) : r(v) {} };
static vector<int> &same(vector<int> &v) { return v; }
static size_t cnt(const vector<int> &v) { return len(v); }
int main() {
    vector<int> v = [1, 2]; V x{v, 1}; printf("%zu\n", len(x.r)); V y = {v, 1}; push(v, 3); printf("%zu %zu\n", len(y.r), len(v));
    W w(v); push(w.r, 4); printf("%zu %zu\n", len(v), cnt(v)); auto &q = v; push(q, 5); vector<int> &s = same(v); push(s, 6); printf("%zu %zu\n", len(v), cnt(v));
    vector<int> a = [1], b = [1, 2]; int c = v[0]; vector<int> &t = c ? a : b; push(t, 9); printf("%zu %zu\n", len(a), len(b));
    const vector<int> &u = v; printf("%d %zu\n", u[1], len(v)); return 0; }
