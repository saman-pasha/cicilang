#include <cstdio>
#include <cstdlib>
#include <vector.pl>
#include <array.pl>
#include <memory.pl>
#include <optional.pl>
#include <string.pl>
template <class T, int N> T last(const array<T, N> &a) { return a[N - 1]; }
template <class T, size_t N> size_t many(const array<T, N> &a) { return N; }
template <class T> void p(const T &x) { printf("any\n"); }
template <class T> void p(const vector<T> &x) { printf("vector of %zu\n", len(x)); }
template <class T> int w(const vector<T> &x) { return 100 + (int)len(x); }
template <class T> int w(const T &x) { return 1; }
template <class T> size_t q(const T &x) { return len(x); }
template <> size_t q(const int &x) { return x; }
template <class T> T val(const optional<T> &o, T d) { return o ? *o : d; }
template <class T> int read(unique_ptr<T> &u) { return u ? (int)*u : -1; }
template <class A, class B> bool same(const A &a, const B &b) { return a == b; }
template <class T> const T &pick(const T &a, const T &b) { return len(a) < len(b) ? b : a; }
template <class T> void grow(vector<T> &v, T x) { static int calls; push(v, x); printf("call %d\n", ++calls); }
template <class T> auto mid(const vector<T> &v) { return v[len(v) / 2]; }
int main() {
    array<int, 3> a = {{1, 2, 3}}; printf("%d %zu\n", last(a), many(a)); vector<int> v = [1, 2]; p(v); p(3); printf("%zu\n", q(4)); optional<int> o = 5, e; printf("%d %d\n", val(o, 1), val(e, 1));
    unique_ptr<int> u = make_unique<int>(9); printf("%d\n", read(u)); string s = "ab", t = "abc"; printf("%d %d\n", same(s, t), same(s, "ab")); printf("%s\n", c_str(pick(s, t))); grow(v, 3); grow(v, 4); vector<double> d; grow(d, 1.5); printf("%d %d %d\n", mid(v), w(v), w(s)); return 0; }
