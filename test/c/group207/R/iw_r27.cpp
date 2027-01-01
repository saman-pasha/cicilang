#include <list>
#include <unordered_map>
#include <map>
#include <vector>
#include <utility>
#include <variant>
#include <new>
#include <cstdio>
#include <algorithm>
#include <tuple>
namespace n1 {
template <class K> struct C { using L = std::list<K>; std::unordered_map<K, typename L::iterator> m; };
int go() { C<int> c; return (int)c.m.size(); }
}
namespace n2 {
template <class K, class V> struct C { using L = std::list<std::pair<K, V>>; std::map<K, typename L::iterator> m; };
int go() { C<int, int> c; return (int)c.m.size(); }
}
namespace n3 {
template <class K, class V> struct C { std::unordered_map<K, typename std::list<std::pair<K, V>>::iterator> m; };
int go() { C<int, int> c; return (int)c.m.size(); }
}
namespace n4 {
template <class K, class V> class C {
    using List = std::list<std::pair<K, V>>;
    std::unordered_map<K, typename List::iterator> index_;
public:
    int n() const { return (int)index_.size(); }
};
int go() { C<int, int> c; return c.n(); }
}
namespace n5 {
template <class K, class V> class C {
    using List = std::list<std::pair<K, V>>;
    List l;
    std::pair<K, typename List::iterator> p;
public:
    C() : l{{1, 2}}, p(3, l.begin()) {}
    int n() const { return p.second->second; }
};
int go() { C<int, int> c; return c.n() - 2; }
}
namespace n6 {
template <class K> struct C { using L = std::list<K>; std::unordered_map<K, typename L::iterator> m; };
int go() { C<int> c; return 0; }
}
namespace n7 {
template <class K> struct C { using L = std::list<K>; std::vector<typename L::iterator> m; }; int go() { C<int> c; return 0; }
}
namespace n8 {
template <class K> struct C { using L = std::list<K>; std::pair<K, typename L::iterator> m; }; int go() { C<int> c; return 0; }
}
namespace n9 {
template <class K> struct C { using L = std::list<K>; std::pair<int, typename L::iterator> m; }; int go() { C<int> c; return 0; }
}
namespace n10 {
template <class T> struct List { struct It { typedef T value_type; T *p; }; typedef It iterator; }; template <class A, class B> struct P { A a; B b; typename B::value_type c; }; template <class K> struct C { using L = List<K>; P<K, typename L::iterator> m; }; int go() { C<int> c; c.m.c = 3; return c.m.c - 3; }
}
namespace n11 {
template <class T> struct List { struct It { typedef T value_type; T *p; }; typedef It iterator; }; template <class A, class B> struct P { A a; B b; typename B::value_type c; }; template <class K> struct C { using L = List<K>; P<int, typename L::iterator> m; }; int go() { C<int> c; c.m.c = 3; return c.m.c - 3; }
}
namespace n12 {
struct A { double v; }; struct B { char c; };
int go() { std::vector<std::variant<A, B>> v; v.emplace_back(B{'x'}); return (int)v.size() - 1; }
}
namespace n13 {
struct A { double v; }; struct B { char c; }; template <class T, class... As> void mk(T *p, As &&... as) { ::new ((void *)p) T(std::forward<As>(as)...); }
int go() { alignas(std::variant<A, B>) char buf[sizeof(std::variant<A, B>)]; auto *p = (std::variant<A, B> *)buf; mk(p, B{'x'}); return (int)p->index() - 1; }
}
namespace n14 {
struct A { double v; }; struct B { char c; }; template <class T, class... As> T mk(As &&... as) { return T(std::forward<As>(as)...); }
int go() { auto p = mk<std::variant<A, B>>(B{'x'}); return (int)p.index() - 1; }
}
namespace n15 {
struct A { double v; }; struct B { char c; };
int go() { B b{'x'}; std::variant<A, B> p(std::move(b)); return (int)p.index() - 1; }
}
namespace n16 {
template <class T> int helper(const T& t) { return (int)t.size(); }
template <class T> int count(const std::vector<T>& t) { return helper(t) + 1; }
template <class T> int howmany(const std::vector<T>& t) { return helper(t) + 1; }
int go() { std::vector<int> p{3}; printf("%d%d\n", howmany(p), count(p)); return 0; }
}
namespace n17 {
template <class T> int rimpl(const T& t) { return std::get<0>(t); }
template <class... Ts> auto reverse(const std::tuple<Ts...>& t) { return rimpl(t); }
int go() { printf("%d\n", reverse(std::make_tuple(1, 2))); return 0; }
}
namespace n18 {
template <class T, std::size_t... I> auto reverse_impl(const T& t, std::index_sequence<I...>) { return std::get<sizeof...(I) - 1>(t); }
template <class... Ts> auto reverse(const std::tuple<Ts...>& t) { return reverse_impl(t, std::index_sequence_for<Ts...>()); }
int go() { printf("%d\n", reverse(std::make_tuple(1, 2))); return 0; }
}
namespace n19 {
template <class T, T... cs> consteval int operator""_n() { return sizeof...(cs); } consteval int operator""_k(unsigned long long v) { return v * 2; } template <char... cs> constexpr int operator""_m() { return sizeof...(cs); }
int go() { return 12_k - 24 + 345_m - 3; }
}
namespace n20 {
template <int N> struct F { char d[N]{}; constexpr F(const char (&s)[N]) { for (int i = 0; i < N; ++i) d[i] = s[i]; } };
template <F S> consteval auto operator""_up() { auto r = S; for (char &c : r.d) if (c >= 'a') c -= 32; return r; }
int go() { constexpr auto u = "shout"_up; return u.d[0] - 'S' + u.d[5]; }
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
  printf(" = %d\n", n15::go());
  printf(" = %d\n", n16::go());
  printf(" = %d\n", n17::go());
  printf(" = %d\n", n18::go());
  printf(" = %d\n", n19::go());
  printf(" = %d\n", n20::go());
}
