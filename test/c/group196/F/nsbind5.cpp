#include <tuple>
#include <map>
#include <string>
std::tuple<int, long, char> t{1, 2, 3}; auto &[a, b, c] = t; std::map<int, int> m{{1, 2}}; const auto [it, ok] = m.insert({3, 4}); const auto &[k, v] = *m.begin(); auto [s1, s2] = std::pair<std::string, int>{"abc", 4}; int main() { a = 9; return std::get<0>(t) + ok + it->second + k + v + (int) s1.size() + s2 - 24; }
