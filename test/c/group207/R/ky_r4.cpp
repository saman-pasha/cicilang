#include <cstdio>
#include <vector>
#include <ranges>
namespace n1 {
namespace mine { int all(std::vector<int> v) { return v.size(); } template <class T> int take(T t) { return (int)t.size() + 10; } template <class... C> int drop(C... c) { return sizeof...(c) + 20; } struct iota { int k; iota(int a, int b) : k(a * b) { } }; int count = 9; int f(std::vector<int> v) { return all(v) + take(v) + drop(v, 1) + iota(2, 3).k + count; } }
using namespace mine; int go() { std::vector<int> v{ 5, 6, 7 }; printf("%d %d %d %d %d\n", mine::all(v), take(v), drop(v), f(v), mine::iota(3, 4).k); return 0; }
}
namespace n2 {
int go() { std::vector<int> v{ 5, 6, 7 }; auto all = [](auto v) { return (int)v.size(); }; auto take = [&](int n) { return v[n]; }; struct drop { int k; }; drop d{ 3 }; for (int x : v | std::views::take(2) | std::views::all) printf("%d ", x); printf("%d %d %d\n", all(v), take(1), d.k); return 0; }
}
namespace n3 {
int go() { std::vector<int> v{ 5, 6, 7 }; auto take = [&](int n) { return v[n]; }; for (int x : v | std::views::take(2)) printf("%d ", x); printf("%d\n", take(1)); return 0; }
}
namespace n4 {
int go() { std::vector<int> v{ 5, 6, 7 }; int take = 1; for (int x : std::views::take(v, 2)) printf("%d ", x + take); printf("%d\n", take); return 0; }
}
namespace n5 {
int go() { std::vector<int> v{ 5, 6, 7 }; struct drop { int k; }; drop d{ 3 }; for (int x : v | std::views::drop(2)) printf("%d ", x); printf("%d\n", d.k); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
}
