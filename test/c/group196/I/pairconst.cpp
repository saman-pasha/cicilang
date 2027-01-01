// the members of a map's element by one name are const as the map and the name are (1.6.214)
#include <map.pl>
#include <vector.pl>
static void f(const map<int, int> &m) {
  for (auto &kv : m) kv.second = 1;
}
int main() {
  map<int, int> m; m[1] = 2; map<int, vector<int>> w;
  for (const auto &kv : m) kv.second = 3;
  for (auto &kv : m) kv.first = 3;
  f(m); return 0; }
