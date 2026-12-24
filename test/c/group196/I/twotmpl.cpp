// class templates over an instance of one name in the file's scope and in two namespaces, each named by its path (1.6.214)
#include <vector.pl>
extern "C" int printf(const char *, ...);
template <class T> struct box { vector<T> v; int kind() const { return 0; } };
namespace a { template <class T> struct box { vector<T> v; int kind() const { return 1; } int f() const; }; template <class T> int box<T>::f() const { return 11; } template <class T> int sz(const box<T> &b) { return b.kind() + (int)len(b.v); } int use() { box<int> x; push(x.v, 1); return x.kind() * 10 + sz(x); }
  namespace b { template <class T> struct box { vector<T> v; int kind() const { return 2; } }; template <class T> struct box<T *> { vector<T *> v; int kind() const { return 3; } }; int use() { box<box<int> *> x; a::box<int> y; return x.kind() * 10 + y.kind(); } } }
int main() { box<int> x; a::box<int> y; a::b::box<int> z; a::b::box<int *> w; ::box<double> q; push(x.v, 1); push(y.v, 2); push(z.v, 3); a::box<a::b::box<int> *> n; push(n.v, &z); printf("%d %d %d %d %d %d %d %d %d %d\n", x.kind(), y.kind(), z.kind(), w.kind(), q.kind(), y.f(), a::sz(y), a::use(), a::b::use(), n.v[0]->kind()); return 0; }
