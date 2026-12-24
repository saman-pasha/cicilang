// a map's element by one name in a range-based for, and a reference bound to a value that is made an instance (1.6.214)
#include <map.pl>
#include <string.pl>
#include <unordered_map.pl>
#include <vector.pl>
#include <stdio.h>
static int tot(const map<string, int> &m) { int t = 0; for (const auto &kv : m) t += (int)len(kv.first) * kv.second; return t; }
int main() {
    map<string, int> m; m["a"] = 1; m["bc"] = 2; for (auto &kv : m) { kv.second++; printf("%s %d\n", c_str(kv.first), kv.second); } printf("%d\n", tot(m)); for (auto kv : m) { kv.second = 0; } printf("%d\n", tot(m));
    map<int, vector<int>> w; push(w[1], 5); push(w[1], 6); for (auto &e : w) push(e.second, e.first); for (const auto &e : w) printf("%d %d\n", (int)len(e.second), e.second[2]); for (auto e : w) printf("%d\n", (int)len(e.second));
    unordered_map<int, int> u; u[4] = 8; for (auto &&p : u) p.second /= p.first; printf("%d\n", u[4]); multimap<int, int> mm; insert(mm, 2, 3); insert(mm, 2, 4); for (const auto &p : mm) printf("%d=%d ", p.first, p.second); printf("\n");
    const string &k = "a text"; const string &j = k; string &&r = "rvalue"; push(r, 's'); printf("%s %d %s\n", c_str(j), (int)len(k), c_str(r)); return 0;
}
