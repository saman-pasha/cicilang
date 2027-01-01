#include <cstdio>
namespace n1 {
struct P { int a,b; }; int go(){ constexpr auto [x,y]=P{1,2}; static_assert(x==1); return y; }
}
namespace n2 {
struct P { int a,b; }; constexpr P p{ 3, 4 }; constexpr auto [u, v] = p; static_assert(u + v == 7); template <class T> int f() { constexpr auto [a, b] = P{ 5, 6 }; static_assert(a == 5); int arr[b] = { 1 }; return sizeof(arr) / sizeof(int) + a; } int go(){ static constexpr auto [x,y]=P{1,2}; static_assert(y==2); constexpr int ar[] = { 7, 8 }; constexpr auto [c, d] = ar; static_assert(d == 8); return f<int>() + x + c; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
}
