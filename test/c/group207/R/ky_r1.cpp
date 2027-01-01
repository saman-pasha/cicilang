#include <type_traits>
#include <utility>
#include <tuple>
#include <cstdio>
#include <ranges>
#include <functional>
namespace n1 {
template <class T> struct V { T t; int k; }; template <class T> struct is_ptr { static constexpr int v = 1; }; template <class T> struct is_ptr<T *> { static constexpr int v = 2; }; template <class T> struct is_ptr<T &> { static constexpr int v = 3; };
template <class T> int f() { return is_ptr<T>::v; }
int go() { return f<V<int> *>() * 100 + f<V<int *>>() * 10 + f<V<int>>(); }
}
namespace n2 {
template <class T> struct V { T t; int k; }; template <class T> struct is_ptr { static constexpr int v = 1; }; template <class T> struct is_ptr<T *> { static constexpr int v = 2; }; template <class T> struct is_ptr<T &> { static constexpr int v = 3; };
template <class T> int f() { return is_ptr<T>::v; }
int go() { return f<V<int> &>() * 10 + f<V<int &>>(); }
}
namespace n3 {
template <class T> struct V { T t; }; int k = 7;
template <class T> int g(V<T> v) { return sizeof(T) * 10 + (int)v.t; }
template <class T> int h(T &&t) { return g(std::forward<T>(t)); }
int go() { short s = 3; V<short &> a{ s }; V<short> b{ 4 }; return h(std::move(a)) + h(b); }
}
namespace n4 {
template <class T> int h(T &&t) { return std::get<0>(std::forward<T>(t)); }
int go() { short s = 3; std::tuple<short &> a{ s }; std::tuple<short> b{ 4 }; return h(std::move(a)) * 10 + h(b); }
}
namespace n5 {
int go(){ int a[]={1,2,3}, c=0; auto even=[&c](int x){ return ++c, x==2; }; auto r=a|std::views::filter(even); for(int x:r) printf("%d %d\n", x, c); return 0; }
}
namespace n6 {
int go(){ int a[]={1,2,3}, c=1; auto even=[&c](int x){ return x % 2 == c; }; auto r=std::ranges::filter_view(a, even); for(int x:r) printf("%d %d\n", x, c); return 0; }
}
namespace n7 {
int go(){ int c=0; auto f=[&c](int x){ return ++c, x * 2; }; std::tuple<decltype(f)> t(f); printf("%d %d\n", std::get<0>(t)(4), c); auto t2 = std::make_tuple(f); printf("%d %d\n", std::get<0>(t2)(4), c); return 0; }
}
namespace n8 {
int go(){ int c=0; auto f=[&c](int x){ return ++c, x * 2; }; auto g = std::bind_front(f, 5); printf("%d %d\n", g(), c); auto h = std::bind_front([](auto p, int k) { return p(k); }, f); printf("%d %d\n", h(4), c); return 0; }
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
}
