// the name of a range-based for is const where its `auto' or its range is, and a map's key always (1.6.214)
#include <vector.pl>
#include <map.pl>
static void f(const vector<int> &c) {
  for (auto &x : c) x = 1;
}
static void g(const vector<const char *> &c) {
  for (auto &x : c) x = "a";
}
static void h(const map<int, int> &c) {
  for (auto &[k, e] : c) e = 1;
}
int main() {
  vector<int> v = [int; 1, 2]; map<int, int> m; m[1] = 2;
  for (const auto &x : v) x = 5;
  for (const auto x : v) x++;
  for (const auto &[k, e] : m) e = 2;
  for (auto &[k, e] : m) k = 2;
  f(v); h(m); return 0; }
