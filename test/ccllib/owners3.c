/* smart pointers, anys and spans of owners (1.6.143; the owner's decision of 2026-12-14, CCLLIB.md's decision 2): a
   unique_ptr and a shared_ptr of strings and vectors drop their object where the last handle ends, a weak_ptr sees it
   end, an any holds a string or a vector and drops, copies and casts it by the value's own functions, and a span sees
   strings that a vector owns. The twin moves out where C does */
#include <stdio.h>
#include <memory.pl>
#include <any.pl>
#include <span.pl>
#include <vector.pl>
#include <string.pl>
static string word(const char *s) { string w = s; append(w, "-of-the-long-name"); return w; }
static size_t total(span<string> s) {
    size_t n = 0;
    for (size_t i = 0; i < len(s); i++) n += len(s[i]);
    return n;
}
int main(void) {
    unique_ptr<string> u = make_unique<string>(word("unique"));
    append(*u, "!");
    printf("unique %s\n", c_str(*u));
    reset(u);
    printf("reset %d\n", u == 0);
    unique_ptr<string> v = make_unique<string>(word("moved"));
    unique_ptr<string> w = v;
    printf("moved %s\n", c_str(*w));
    vector<int> e;
    unique_ptr<vector<int>> uv = make_unique<vector<int>>(e);
    push(*uv, 3);
    push(*uv, 4);
    printf("vector %zu\n", len(*uv));
    unique_ptr<string> fo = make_unique_for_overwrite<string>();
    append(*fo, "over");
    shared_ptr<string> so = make_shared_for_overwrite<string>();
    append(*so, "shared-over");
    printf("overwrite %s %s\n", c_str(*fo), c_str(*so));
    shared_ptr<string> s = make_shared<string>(word("shared"));
    shared_ptr<string> s2 = clone(s);
    weak_ptr<string> wk = s;
    printf("shared %s %zu\n", c_str(*s2), use_count(s));
    reset(s);
    printf("left %s %zu %d\n", c_str(*s2), use_count(s2), expired(wk));
    reset(s2);
    printf("expired %d\n", expired(wk));
    any<> a = word("any");
    any<> b = clone(a);
    string ab = any_cast<string>(b);
    any<> n = 5;
    swap(a, n);
    string nb = any_cast<string>(n);
    printf("any %s %s %d\n", c_str(ab), c_str(nb), any_cast<int>(a));
    reset(n);
    vector<int> f;
    push(f, 7);
    any<> c = f;
    vector<int> g = any_cast<vector<int>>(c);
    printf("any vector %zu %d\n", len(g), has_value(n));
    vector<string> names = [word("a"), word("bb"), word("ccc")];
    span<string> sp = names;
    span<string> tail = subspan(sp, 1);
    printf("span %zu %zu %s\n", total(sp), len(tail), c_str(tail[1]));
    return 0;
}
