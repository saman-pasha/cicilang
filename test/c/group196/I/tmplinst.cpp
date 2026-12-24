#include <cstdio>
#include <cstdlib>
#include <vector.pl>
#include <map.pl>
#include <string.pl>
struct Own { int n; };
static int len(const Own &o) { return o.n; }
template <class T> size_t cnt(const T &v) { return len(v); }
template <class T> T first(vector<T> &v) { return v[0]; }
template <typename T> T total(const vector<T> &v) { T s = 0; for (size_t i = 0; i < len(v); i++) s += v[i]; return s; }
template <class T> vector<T> twice(vector<T> v) { size_t n = len(v); for (size_t i = 0; i < n; i++) { T x = v[i]; push(v, x); } return v; }
template <class K, class V> V look(const map<K, V> &m, const K &k, V none) { return contains(m, k) ? get(m, k) : none; }
template <class T> int depth(vector<T> &v, int n) { return n == 0 ? (int)len(v) : depth(v, n - 1); }
template <class T> void show(const char *w, T *p, size_t n) { vector<T> v; for (size_t i = 0; i < n; i++) push(v, p[i]); printf("%s %zu %d\n", w, len(v), (int)total(v)); }
template <class T> T plain(T a, T b) { return a < b ? b : a; }
struct Bag { vector<int> items; int sum() { return total(items) + first(items); } };
int main() {
    vector<int> v = [7, 2]; vector<double> d = [1.5, 2.25]; vector<string> s = ["ab", "c"]; Own o{5};
    printf("%zu %zu %zu %zu\n", cnt(v), cnt(d), cnt(s), cnt(o)); printf("%d %g %d\n", first(v), first(d), first<int>(v)); printf("%d %g\n", total(v), total(d));
    vector<int> t = twice(clone(v)); printf("%zu %d\n", len(t), t[3]); map<int, double> m = [1: 0.5]; printf("%g %g\n", look(m, 1, 9.0), look(m, 2, 9.0)); printf("%d\n", depth(v, 3));
    int a[3] = {1, 2, 3}; show("a", a, 3); printf("%d %g\n", plain(1, 2), plain(1.5, 0.5)); Bag b; push(b.items, 4); printf("%d\n", b.sum()); auto f = [&](int k) { return total(v) * k; }; printf("%d\n", f(2)); return 0; }
