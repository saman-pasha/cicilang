// FLAGS: -std=c++20
// C++'S RANGE-BASED FOR AND <=> OVER INSTANCES (1.6.214)
#include <cstdio>
#include <compare>
#include <string.pl>
#include <string_view.pl>
#include <vector.pl>
#include <optional.pl>
#include <set.pl>
#include <map.pl>
#include <list.pl>
#include <variant.pl>
static vector<int> mk() { vector<int> v(3, 7); return v; }
int main() {
    vector<int> v = [1, 2, 3], w(2); int s = 0; for (int x : v) s += x; for (auto &x : v) x *= 2; for (const auto &x : mk()) s += x; printf("%d %d %zu %d\n", s, v[2], len(w), w[1]);
    string t(3, 'x'), u("abcdef", 2), q = "a\0b"s; printf("%s %s %zu %zu\n", c_str(t), c_str(u), len(q), len("ab"sv)); for (char c : u) printf("%c.", c); printf("\n");
    vector<string> a = ["p", "qq"]; size_t n = 0; for (auto &e : a) { push(e, '!'); n += len(e); } for (string e : a) n += len(e); printf("%zu %s\n", n, c_str(a[1]));
    set<int> z = [3, 1, 2]; for (int k : z) printf("%d ", k); map<int, int> m = [1: 10, 2: 20]; for (auto &[k, e] : m) { e += k; printf("%d=%d ", k, e); } printf("%d\n", m[2]);
    list<int> l = [4, 5]; for (auto x : l) { if (x == 4) continue; printf("%d\n", x); } for (int x : [7, 8]) printf("%d ", x); printf("\n");
    printf("%d %d %d\n", ("ab"s <=> "b"s) < 0, (u <=> u) == 0, (t <=> u) > 0); auto r = t <=> u; printf("%d\n", r == std::strong_ordering::greater);
    optional<double> d = 1.5, e = 0.0 / 0.0; printf("%d %d\n", (d <=> e) == std::partial_ordering::unordered, (d <=> d) == 0); variant<int, string> x = 1, y = "a"; printf("%d\n", (x <=> y) < 0);
    return 0;
}
