// a range-based for over a map whose key owns and over a const one, a multimap, a value binding's copy, a const span's elements; the address of what a member function gives (1.6.214)
#include <map.pl>
#include <string.pl>
#include <unordered_map.pl>
#include <vector.pl>
#include <span.pl>
#include <stdio.h>
static int tot(const map<string, vector<int>> &m) { int t = 0; for (const auto &[k, v] : m) { t += (int)len(k); for (int x : v) t += x; } return t; }
static int cnt(const map<int, int> &m) { int t = 0; for (auto &[k, v] : m) t += k * v; return t; }
static void fill(const span<int> s) { for (auto &x : s) x *= 3; }
struct hol { vector<int> v; const vector<int> &get() const { return v; } };
int main() {
    map<string, int> m; m["one"] = 1; m["two"] = 2; for (auto &[k, v] : m) { v += 5; printf("%s %d\n", c_str(k), v); } printf("%d\n", m["one"]); for (auto &[k, v] : m) if (v == 6) printf("%d %s\n", &k == key(m, begin(m)), c_str(k));
    map<string, vector<int>> w; push(w["ab"], 3); push(w["cde"], 4); push(w["cde"], 5); printf("%d\n", tot(w)); for (auto &[k, v] : w) push(v, 1); printf("%d\n", tot(w));
    map<int, int> i = [1: 2, 3: 4]; printf("%d\n", cnt(i)); for (auto [k, v] : i) { v = 9; } printf("%d\n", cnt(i)); unordered_map<string, int> u; u["x"] = 7; for (auto &[k, v] : u) { v *= 2; printf("%s %d\n", c_str(k), v); }
    multimap<int, string> mm; insert(mm, 1, "a"); insert(mm, 1, "b"); insert(mm, 0, "c"); for (const auto &[k, v] : mm) printf("%d%s ", k, c_str(v)); printf("\n");
    hol h; push(h.v, 4); push(h.v, 5); fill(h.v); const auto *p = &h.get(); printf("%d %d\n", (int)len(*p), (*p)[1]); return 0;
}
