// partial specializations of class templates over an instance: a pointer, a const pointer, an instance, two of one type, a constant (1.6.214)
#include <vector.pl>
#include <string.pl>
extern "C" int printf(const char *, ...);
template <class T> struct box { vector<T> v; void put(const T &x) { push(v, x); } int kind() const { return 0; } int n() const; };
template <class T> int box<T>::n() const { return (int)len(v); }
template <class T> struct box<T *> { vector<T *> v; void put(T *x) { push(v, x); } int kind() const { return 1; } int sum() const; };
template <class T> int box<T *>::sum() const { int s = 0; for (T *p : v) s += (int)*p; return s; }
template <class T> struct box<const T *> { vector<const T *> v; int kind() const { return 2; } };
template <class T> struct box<vector<T>> { vector<T> v; int kind() const { return 3; } };
template <class K, class V> struct two { vector<K> k; vector<V> v; int kind() const { return 0; } }; template <class K> struct two<K, K> { vector<K> k; int kind() const { return 1; } }; template <class V> struct two<int, V> { vector<V> v; int kind() const { return 2; } }; template <> struct two<int, char> { vector<char> v; int kind() const { return 3; } };
namespace n { template <class T, int N> struct ar { vector<T> v; int kind() const { return N; } }; template <class T> struct ar<T, 0> { vector<T> v; int kind() const { return -1; } }; }
int main() { box<int> a; a.put(1); int k = 5; box<int *> b; b.put(&k); b.put(&k); box<const int *> c; box<vector<int>> d; push(d.v, 3); printf("%d %d %d %d %d %d\n", a.kind(), a.n(), b.kind(), b.sum(), c.kind(), d.kind()); two<int, double> e; two<double, double> f; two<double, int> g; two<int, char> h; n::ar<int, 3> i; n::ar<int, 0> j; printf("%d %d %d %d %d %d\n", e.kind(), f.kind(), g.kind(), h.kind(), i.kind(), j.kind()); return 0; }
