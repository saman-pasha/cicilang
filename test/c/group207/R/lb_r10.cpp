#include <cstdio>
#include <set>
#include <vector>
#include <ranges>
#include <queue>
namespace n2 {
int go() { std::vector<int> v{1, 2}; auto m = v | std::ranges::to<std::set>(); for (int n : m) printf("%d\n", n); return 0; }
}
namespace n8 {
int go() { std::vector v{4, 1, 3}; std::priority_queue q(std::from_range, v); printf("%d\n", q.top()); return 0; }
}
int main() {
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n8::go());
}
