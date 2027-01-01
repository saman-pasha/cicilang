#include <cstdio>
#include <map>
#include <string>
#include <utility>
#include <vector>
struct Val { std::string name; int n; };
struct Deep { Val v; std::vector<int> xs; };
int f(std::pair<const int, Val> &&q) { return q.second.n; }
int main() {
  std::pair<const int, Val> p = {4, {"delta", 4}}; std::pair<const int, Val> q({5, {"eps", 5}});
  std::map<int, Val> m; m.insert({1, {"a", 10}}); m.insert({2, {"b", 20}}); m[3] = {"c", 30};
  std::pair<int, Deep> d = {7, {{"z", 1}, {1, 2, 3}}};
  for (auto &[k, v] : m) printf("%d:%s/%d ", k, v.name.c_str(), v.n);
  printf("%s %d %s %d %d %s %zu\n", p.second.name.c_str(), p.second.n, q.second.name.c_str(), q.second.n, f({4, {"delta", 9}}), d.second.v.name.c_str(), d.second.xs.size());
}
