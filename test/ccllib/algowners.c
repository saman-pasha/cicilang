/* the algorithms over elements that own (1.6.145; the owner's decision of 2026-12-14, CCLLIB.md's decision 2): sort,
   stable_sort, partial_sort and reverse trade strings in place, in a vector, a deque, an array and a span; count, find,
   min_element, max_element, the searches, equal and lexicographical_compare read them in place, and the vector keeps
   each; a vector of vectors sorts by its relations, swap_values trades two strings and two vectors by their own swap,
   and a vector of own pointers reverses. Through 1.6.144 count and the sorts read each element by value, which moves a
   string out of its vector. The twin does it over std:: */
#include <stdlib.h>
#include <stdio.h>
#include <vector.pl>
#include <deque.pl>
#include <array.pl>
#include <span.pl>
#include <algorithm.pl>
#include <string.pl>
static string word(const char *s) { string w = s; append(w, "-of-a-long-name-past-sixteen"); return w; }
static void show(const char *what, vector<string> *v) {
    printf("%s:", what);
    for (size_t i = 0; i < len(*v); i++) printf(" %.5s", c_str((*v)[i]));
    printf("\n");
}
int main(void) {
    vector<string> v;
    push(v, word("pear"));
    push(v, word("apple"));
    push(v, word("fig"));
    push(v, word("kiwi"));
    push(v, word("apple"));
    sort(v);
    show("sort", &v);
    reverse(v);
    show("reverse", &v);
    stable_sort(v);
    show("stable_sort", &v);
    reverse(v);
    partial_sort(v, 2);
    printf("partial_sort: %.5s %.5s\n", c_str(v[0]), c_str(v[1]));
    sort(v);
    string a = word("apple"), k = word("kiwi"), z = word("zzz");
    printf("count %zu %zu\n", count(v, a), count(v, z));
    printf("find %zu %zu\n", find(v, k), find(v, z));
    printf("min %zu max %zu\n", min_element(v), max_element(v));
    printf("lower %zu upper %zu\n", lower_bound(v, a), upper_bound(v, a));
    printf("search %d %d\n", binary_search(v, k), binary_search(v, z));
    vector<string> w = clone(v);
    printf("equal %d", equal(v, w));
    string gone = pop(w);
    printf(" %d less %d %d\n", equal(v, w), lexicographical_compare(w, v), lexicographical_compare(v, w));
    printf("len %zu %zu, %.5s\n", len(v), len(w), c_str(v[4]));
    deque<string> d;
    push(d, word("b"));
    push_front(d, word("c"));
    push(d, word("a"));
    sort(d);
    printf("deque: %.1s %.1s %.1s\n", c_str(d[0]), c_str(d[1]), c_str(d[2]));
    array<string, 3> r = {0};
    r[0] = word("y");
    r[1] = word("x");
    r[2] = word("w");
    sort(r);
    printf("array: %.1s %.1s %.1s\n", c_str(r[0]), c_str(r[1]), c_str(r[2]));
    span<string> s = v;
    reverse(s);
    printf("span: %.5s, vector: %.5s\n", c_str(s[0]), c_str(v[0]));
    vector<vector<int>> vv;
    vector<int> e1 = [3, 1];
    vector<int> e2 = [2];
    push(vv, e1);
    push(vv, e2);
    sort(vv);
    printf("vv: %d %zu\n", vv[0][0], len(vv[1]));
    string s1 = word("one"), s2 = word("two");
    swap_values(s1, s2);
    vector<int> x = [1, 2], y = [3];
    swap_values(x, y);
    printf("swap: %.3s %.3s, %zu %zu\n", c_str(s1), c_str(s2), len(x), len(y));
    vector<own int *> vp;
    for (int i = 1; i <= 3; i++) { own int *p = (int *)malloc(sizeof *p); if (!p) return 1; *p = i; push(vp, p); }
    reverse(vp);
    printf("own: %d %d %d\n", *vp[0], *vp[1], *vp[2]);
    return 0;
}
