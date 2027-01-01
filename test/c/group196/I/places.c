/* A VALUE OF ANOTHER TYPE AT AN ARGUMENT AND A RETURN (1.6.214), as C++'s converting constructors make it */
#include <stdio.h>
#include <optional.pl>
#include <span.pl>
#include <vector.pl>
#include <string.pl>
#include <variant.pl>
static int get(optional<int> o) { return value_or(o, -1); }
static optional<int> half(int x) { if (x % 2) return nullopt; return x / 2; }
static optional<string> name(int k) { if (k == 0) return "zero"; if (k == 1) { string s = "one"; return s; } return nullopt; }
static string text(int k) { return k ? "yes" : "no"; }
static vector<int> list(int k) { return k ? [1, 2] : [3]; }
static variant<int, string> pick(int k) { if (k) return "text"; return 5; }
static int sum(span<const int> s) { int t = 0; for (size_t i = 0; i < len(s); i++) t += s[i]; return t; }
int main(void) {
    printf("%d %d %d\n", get(5), get(nullopt), get(half(8)));
    int a[3] = {1, 2, 3}; vector<int> v = [4, 5]; span<int> s = v;
    printf("%d %d %d\n", sum(a), sum(v), sum(s));
    string t = text(1); printf("%s %s %zu %zu\n", c_str(t), c_str(text(0)), len(list(1)), len(list(0)));
    for (int i = 0; i < 3; i++) { optional<string> o = name(i); printf("%d %s\n", has_value(o), has_value(o) ? c_str(*o) : "-"); }
    printf("%zu %zu\n", index(pick(0)), index(pick(1)));
    int (*f)(optional<int>) = get; printf("%d\n", f(9));
    return 0;
}
