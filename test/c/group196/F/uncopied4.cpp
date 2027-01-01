#include <memory>
#include <utility>
struct Q { Q() {} Q(Q &&o) : k(o.k) { o.k = 0; } int k = 5; }; struct D { D() {} D(const D &) = delete; D(D &&) {} int k = 1; ~D() {} };
int g(Q q) { return q.k; } int u(std::unique_ptr<int> p) { return *p; } int d(D x) { return x.k; }
template <class T> int t(T x) { return x.k; }
struct A { A(Q q, int = 0) : v(q.k) {} int v; };
int main() { Q q; std::unique_ptr<int> p(new int(3)); return g(std::move(q)) + g(Q()) + u(std::move(p)) + d(D()) + t(Q()) + t(D()); }
