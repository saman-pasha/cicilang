#include <cstdio>
#include <tuple>
#include <utility>
#include <type_traits>
int main() { const auto [a, b] = std::pair<int, long>{1, 2}; auto [c, d] = std::pair<int, long>{1, 2}; std::tuple<int, int &> t{3, *new int(4)}; const auto &[e, f] = t; auto &[g, h] = t; auto &&[i, j] = std::tuple<int, char>{5, 'c'};
 printf("%d%d%d%d%d%d%d%d\n", std::is_same_v<decltype(a), const int>, std::is_same_v<decltype(c), int>, std::is_same_v<decltype(e), const int>, std::is_same_v<decltype(f), int &>, std::is_same_v<decltype(g), int>, std::is_same_v<decltype(h), int &>, std::is_same_v<decltype(i), int>, std::is_same_v<decltype((a)), const int &>); }
