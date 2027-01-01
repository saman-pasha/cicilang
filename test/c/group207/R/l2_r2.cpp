#include <string>
#include <iostream>
#include <sstream>
#include <cstdio>
#include <fstream>
#include <initializer_list>
#include <utility>
#include <type_traits>
#include <variant>
#include <vector>
#include <any>
#include <optional>
namespace n1 {
std::istream &f(std::istream &i, std::string &s) { return std::getline(i, s); } std::istream &g(std::istream &i, std::string &s) { std::istream &r = std::getline(i, s, ','); return r; } struct L { std::string s; friend std::istream &operator>>(std::istream &i, L &l) { return std::getline(i, l.s); } };
int go() { std::istringstream i("ab\ncd,e\nfg"); std::string s; f(i, s); printf("%s ", s.c_str()); g(i, s); printf("%s ", s.c_str()); L l; while (i >> l) printf("[%s]", l.s.c_str()); auto &r = std::getline(i, s); printf(" %d\n", (bool)r); return 0; }
}
namespace n2 {
std::ostringstream mk() { std::ostringstream o; o << 42; return o; }
int go() { std::ostringstream a; a << 1; std::ostringstream b(std::move(a)); b << 2; printf("%s ", b.str().c_str()); std::istringstream i("7 8"); int x = 0; i >> x; std::istringstream j(std::move(i)); int y = 0; j >> y; printf("%d %d ", x, y); std::stringstream s("z"); std::stringstream t(std::move(s)); std::string q; t >> q; printf("%s ", q.c_str());
  std::ofstream f("/dev/null"); std::ofstream g(std::move(f)); g << "x"; printf("%d %d ", g.is_open(), f.is_open()); std::ostringstream c = mk(); printf("%s\n", c.str().c_str()); return 0; }
}
namespace n3 {
template <class T> struct V { T t; int k = 0; V() { } V(std::initializer_list<T> l) : k(l.size()) { } V(std::initializer_list<T> l, int m) : k(l.size() * m) { } }; template <unsigned long I> struct ip { };
template <class... Ts> struct Va { int r; template <unsigned long I, class U, class... A, class T = V<U>, std::enable_if_t<std::is_constructible_v<T, std::initializer_list<U> &, A...>, int> = 0> explicit constexpr Va(ip<I>, std::initializer_list<U> il, A &&...a) : r(T(il, std::forward<A>(a)...).k) { } template <unsigned long I, class... A> explicit Va(ip<I>, A &&...a) : r(-1) { } };
int go() { Va<int> z(ip<0>(), { 1, 2, 3 }); Va<int> y(ip<0>(), { 1, 2, 3 }, 4); return z.r * 10 + y.r; }
}
namespace n4 {
int go() { std::any a; a.emplace<std::vector<int>>({1, 2, 3, 4}); return std::any_cast<std::vector<int> &>(a).size(); }
}
namespace n5 {
int go() { std::variant<std::vector<int>, char> z; z.emplace<0>({4, 5}); return std::get<0>(z).size(); }
}
namespace n6 {
int go() { std::optional<std::vector<int>> o(std::in_place, {7, 8}); int k = o->size(); o.emplace({9}); return k * 10 + o->size(); }
}
namespace n7 {
int go() { std::variant<std::string, int> w(std::in_place_type<std::string>, {'a', 'b'}); return std::get<0>(w).size(); }
}
namespace n8 {
template <class... T> int q(T... t) { return sizeof...(t); } struct P { int a, b; };
int go() { return q<P>({1, 2}); }
}
namespace n9 {
template <class... T> int q(T... t) { return sizeof...(t); } struct P { int a, b; }; template <class T> T mk(T t) { return t; }
int go() { return q<P, P>({1, 2}, {3, 4}) + q<P>(P{1, 2}) + mk<P>({5, 6}).b; }
}
namespace n10 {
template <class... T> int s(std::initializer_list<T>... l) { return sizeof...(l); }
int go() { return s({1, 2}, {3}); }
}
namespace n11 {
template <class T> int s(std::initializer_list<T> l) { return l.size(); } template <class T, class U> int s(std::initializer_list<T> l, std::initializer_list<U> m) { return l.size() * 10 + m.size() + sizeof(U); }
int go() { return s({1, 2}, {'3'}) + s({1, 2, 3}); }
}
namespace n12 {
template <class... T> int s(std::initializer_list<T>... l) { return (l.size() + ... + 0); }
int go() { return s({1, 2}) ; }
}
namespace n13 {
struct Sq { int n; template <class It> Sq(It a, It b) : n(b - a) { } template <class T> Sq(std::initializer_list<T> l) : n(l.size()) { } Sq() : n(-1) { } };
int go() { Sq q{1, 2, 3}; Sq r({1, 2}); Sq s = {4, 5, 6, 7}; Sq t{}; Sq u{'a'}; return q.n * 1000 + r.n * 100 + s.n * 10 + t.n + u.n; }
}
namespace n14 {
struct Res { int k; }; struct Sub : Res { }; template <class T> struct Al { Res *r; Al(Res *p) : r(p) { } template <class U> Al(const Al<U> &o) : r(o.r) { } };
template <class T, class A> struct Ls { int n; typedef A allocator_type; typedef T value_type; Ls(const A &a) : n(0) { } Ls(unsigned long k, const T &v) : n(-5) { } Ls(unsigned long k, const T &v, const A &a) : n(-6) { } Ls(std::initializer_list<T> l) : n(l.size()) { } Ls(std::initializer_list<T> l, const A &a) : n(l.size() * 10 + a.r->k) { } Ls(const Ls &o, const A &a) : n(-7) { } Ls(Ls &&o, const A &a) : n(-8) { } template <class It> Ls(It b, It e) : n(-9) { } };
int go() { Sub s; s.k = 3; Ls<int, Al<int>> l({1, 2, 3}, &s); Ls<int, Al<int>> m({1, 2}, Al<int>(&s)); return l.n * 2 + m.n; }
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
  printf(" = %d\n", n11::go());
  printf(" = %d\n", n12::go());
  printf(" = %d\n", n13::go());
  printf(" = %d\n", n14::go());
}
