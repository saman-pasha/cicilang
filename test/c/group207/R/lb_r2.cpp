#include <cstdio>
#include <list>
#include <map>
#include <memory>
#include <vector>
#include <set>
#include <utility>
#include <string>
#include <unordered_map>
namespace n1 {
struct A { int *n; explicit A(int *n) : n(n) {} };
template <class T, class Al> struct L { T *cap; Al al; L() = default; explicit L(const Al &a) : cap(), al(a) {} };
template <class T, class Al> struct V { L<T, Al> lay; V() = default; explicit V(const Al &a) : lay(a) {} int f() { return *lay.al.n; } };
int go() { int k = 3; V<int, A> v(A{ &k }); return v.f(); }
}
namespace n2 {
struct A { int *n; explicit A(int *n) : n(n) {} };
template <class T, class Al> struct L { T *cap; Al al; L() noexcept(noexcept(Al())) = default; explicit L(const Al &a) : cap(), al(a) {} };
template <class T, class Al> struct V { L<T, Al> lay; V() noexcept(noexcept(Al())) {} explicit V(const Al &a) : lay(a) {} int f() { return *lay.al.n; } };
int go() { int k = 3; V<int, A> v(A{ &k }); return v.f(); }
}
namespace n3 {
struct A { int *n; explicit A(int *n) : n(n) {} };
template <class T, class Al> struct L { T *cap; Al al; L() : cap() {} explicit L(const Al &a) : cap(), al(a) {} };
template <class T, class Al> struct V { L<T, Al> lay; V() {} explicit V(const Al &a) : lay(a) {} int f() { return *lay.al.n; } };
int go() { int k = 3; V<int, A> v(A{ &k }); return v.f(); }
}
namespace n4 {
struct A { int *n; explicit A(int *n) : n(n) {} };
template <class T, class Al> struct L { T *cap; Al al; L() : cap() {} explicit L(const Al &a) : cap(), al(a) {} };
template <class T, class Al> struct V { L<T, Al> lay; V(int k) {} explicit V(const Al &a) : lay(a) {} int f() { return *lay.al.n; } };
int go() { int k = 3; V<int, A> v(A{ &k }); return v.f(); }
}
namespace n5 {
template <class T> struct CA { using value_type = T; int *n; explicit CA(int *n) : n(n) {} template <class U> CA(const CA<U> &o) : n(o.n) {}
  T *allocate(std::size_t k) { ++*n; return std::allocator<T>{}.allocate(k); } void deallocate(T *p, std::size_t k) { --*n; std::allocator<T>{}.deallocate(p, k); }
  template <class U> bool operator==(const CA<U> &o) const { return n == o.n; } };
int go() { int n = 0; { std::vector<int, CA<int>> v(CA<int>{&n}); for (int i = 0; i < 9; i++) v.push_back(i); printf("%d %zu\n", n, v.size()); std::list<int, CA<int>> l(CA<int>{&n}); l.push_back(1); l.push_front(2); printf("%d\n", n);
  std::map<int, int, std::less<int>, CA<std::pair<const int, int>>> m(CA<std::pair<const int, int>>{&n}); m[3] = 4; printf("%d %d\n", n, m[3]); } printf("%d\n", n); return 0; }
}
namespace n6 {
struct It { int *p; It(int *p) : p(p) {} }; struct P { int a; char b; }; struct CIt { int *p; CIt(It i) : p(i.p) {} };
struct M { template <class I> int insert(I f, I l) { return 1; } int insert(It p, const P &v) { return 2; } int insert(It p, P &&v) { return 3; } };
struct M2 { template <class I> int insert(I f, I l) { return 1; } int insert(CIt p, const P &v) { return 2; } int insert(CIt p, P &&v) { return 3; } };
template <class T> struct M3 { typedef T V; template <class I> int insert(I f, I l) { return 1; } int insert(CIt p, const V &v) { return 2; } int insert(CIt p, V &&v) { return 3; } };
int go() { M m; M2 n; M3<P> o; int x = 0; return m.insert(It(&x), {7, 'c'}) * 100 + n.insert(It(&x), {7, 'c'}) * 10 + o.insert(It(&x), {7, 'c'}); }
}
namespace n7 {
template <class I> int ins(I f, I l) { return 1; } struct P { int a; char b; }; struct Q { int *p; }; template <class T> int ins(Q q, const T &t, int z = 1) { return 2; } int ins(const Q &, const P &v) { return 3; }
int go() { Q q{ nullptr }; return ins(q, {7, 'c'}) * 10 + ins(q, {nullptr}); }
}
namespace n8 {
int go() { std::map<int, char> m{{5, 'a'}}; char c = 'z'; auto e = m.insert(m.end(), {7, c}); return e->second - 'a' + m.size(); }
}
namespace n9 {
int go() { std::vector<std::pair<int, int>> v; v.insert(v.begin(), {1, 2}); v.insert(v.end(), {3, 4}); std::multimap<int, int> mm; mm.insert(mm.begin(), {4, 5}); std::set<std::pair<int, int>> s; s.insert(s.end(), {1, 2}); return v[0].second * 10 + v[1].first + mm.size() + s.size(); }
}
namespace n10 {
int go() { std::map<std::string, int> m; std::pair<const std::string, int> p{"q", 4}; m.insert(m.end(), {"a", 1}); m.insert(m.begin(), {p}); std::unordered_map<int, int> u; u.insert(u.end(), {3, 4}); u.insert({5, 6}); return m["a"] * 10 + m["q"] + u[3] + u[5]; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
}
