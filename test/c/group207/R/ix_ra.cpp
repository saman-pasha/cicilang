#include <cstdio>
#include <iterator>
namespace n11 {
struct path { int k; path(int k = 0) : k(k) { } ~path() { printf("~%d ", k); } class iterator; iterator begin() const; iterator end() const; };
class path::iterator { public: iterator() : st() { } iterator(const iterator &) = default; ~iterator() = default; iterator(int k) : st(k) { } int operator*() const { return st.k; } bool operator!=(const iterator &o) const { return st.k != o.st.k; } iterator &operator++() { st.k++; return *this; } private: path st; };
path::iterator path::begin() const { return iterator(0); } path::iterator path::end() const { return iterator(k); }
int go() { path p(2); for (int i : p) printf("%d ", i); path::iterator x = p.begin(); printf("%d\n", *x); return 0; }
}
struct tuple { struct pair { int a; pair(int a, int b) : a(a + b) { } }; pair f() const { return pair(3, 4); } };
int main() { n11::go(); printf("%d\n", tuple().f().a); return 0; }
