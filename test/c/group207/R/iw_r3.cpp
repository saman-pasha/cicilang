#include <utility>
#include <string>
#include <algorithm>
#include <functional>
#include <vector>
#include <ranges>
#include <cstdio>
#include <array>
namespace n1 {
struct Val { std::string name; int n; };
int go() { std::pair<const int, Val> q = {4, {"delta", 4}}; return q.second.n - 4; }
}
namespace n2 {
struct Val { std::string name; int n; };
int go() { std::pair<const int, Val> q({4, {"delta", 4}}); return q.second.n - 4; }
}
namespace n3 {
struct Val { std::string name; int n; };
int f(std::pair<const int, Val> &&q) { return q.second.n; } int go() { return f({4, {"delta", 4}}) - 4; }
}
namespace n4 {
struct Val { const char *name; int n; };
int f(std::pair<const int, Val> &&q) { return q.second.n; } int go() { return f({4, {"delta", 4}}) - 4; }
}
namespace n5 {
int go() { int a[3] = {1, 2, 3}, b[3]; std::transform(a, a + 3, b, [](int x) { return x * 2; }); return b[2] - 6; }
}
namespace n6 {
int go() { int a[3] = {1, 2, 3}, b[3]; std::transform(a, a + 3, b, std::negate<int>()); return b[2] + 3; }
}
namespace n7 {
int go() { std::vector<int> a = {1, 2, 3}, b(3); std::transform(a.begin(), a.end(), b.begin(), [](int x) { return x * 2; }); return b[2] - 6; }
}
namespace n8 {
int go() { std::vector<int> v{1, 2, 3}; auto t = v | std::views::transform([](int x) { return x * 2; }); int s = 0; for (int x : t) s += x; return s - 12; }
}
namespace n9 {
int go() { std::vector<int> v{1, 2, 3}; auto t = v | std::views::transform([](int x) { return x * 2; }); int s = 0; for (int x : t) s += x; return s - 12; }
}
namespace n10 {
template <int N> struct M { int a[N]; }; template <unsigned N> int f(const M<N> &) { return 1; } template <class T> int f(const T &) { return 2; }
template <class T, std::size_t N> using Arr = std::array<T, N>; template <class T, std::size_t N> int ar(const Arr<T, N> &a) { return N; }
enum E { e1 = 1, e2 }; template <E V> struct Q { }; template <E V> int q(Q<V>) { return V; } template <class T, T V> struct C { }; template <class T, T V> int c(C<T, V>) { return V; }
typedef unsigned long ul; template <ul N> int s(std::array<int, N>) { return N; } template <bool B> struct W { }; template <bool B> int w(W<B>) { return B; } struct S { template <std::size_t N> int m(const std::array<int, N> &) { return N; } };
int go() { printf("%d %d %d %d %d %d %d\n", f(M<3>{}), ar(Arr<int, 4>{}), q(Q<e2>{}), c(C<char, 'a'>{}), s(std::array<int, 6>{}), w(W<true>{}), S().m(std::array<int, 7>{})); return 0; }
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
