#include <vector>
#include <string>
#include <map>
#include <utility>
#include <cstdio>
struct P { int a; bool operator<(const P &o) const { return a < o.a; } };
namespace n {
template <class A, class B> struct pr { A a; B b; static int c; pr() : a(1), b() {} int get() const { return a; } }; template <class A, class B> int pr<A, B>::c = 4;
namespace m { template <class T> class box { T t; public: box(T x) : t(x) {} T get() const { return t; } }; }
}
template struct n::pr<int, P>;
template class n::m::box<long>;
template class std::vector<int>;
template class std::vector<P>;
template struct std::pair<int, P>;
struct N { int n; N(int k) : n(k) {} };
template class std::vector<N>;
int main() { std::vector<int> v{1, 2}; std::vector<P> w(3); std::pair<int, P> q{1, P{4}}; n::pr<int, P> p; n::m::box<long> b(7); printf("%zu %zu %d %d %d %ld\n", v.size(), w.size(), q.second.a, p.get(), n::pr<int, P>::c, b.get()); }
