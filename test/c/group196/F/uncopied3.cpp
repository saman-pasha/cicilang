#include <memory>
#include <utility>
struct Q { Q() {} Q(Q &&o) : k(o.k) { o.k = 0; } int k = 5; }; struct D { D() {} D(const D &) = delete; D(D &&) {} int k = 1; ~D() {} };
int g(Q q) { return q.k; } int u(std::unique_ptr<int> p) { return *p; } int d(D x) { return x.k; }
template <class T> int t(T x) { return x.k; }
int bad(D &x) { return d(x); }
int bad2(Q &x) { return t(x); }
int bad3(D &x) { return t(x); }
int bad4(const Q &x) { return g(x); }
struct A { A(Q q, int = 0) : v(q.k) {} int v; };
int bad5(Q &q) { A *a = new A(q); int r = a->v; delete a; return r; }
int bad6(Q &q) { return A{q}.v; }
int main() { Q q; std::unique_ptr<int> p(new int(3)); return g(std::move(q)) + g(Q()) + u(std::move(p)) + d(D()) + t(Q()) + t(D()); }
