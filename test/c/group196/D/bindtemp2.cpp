// ... the map's own: a key of a std::string made of a literal
#include <map>
#include <string>
#include <cstdio>
struct P { int x, y; };
int main() {
  std::map<std::string, int> m; auto [it, ok] = m.insert({"a", 9}); auto [i2, o2] = m.emplace("a", 3); std::printf("%s %d %d %d %d\n", it->first.c_str(), it->second, ok, i2->second, o2);
  std::map<std::string, P> q; auto [i3, o3] = q.try_emplace("k", P{4, 5}); i3->second.y++; std::printf("%d %d %d\n", i3->second.x, i3->second.y, o3); return 0; }
