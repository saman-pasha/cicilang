// the twin of algowners.c over std::: the algorithms over strings, vectors and unique_ptrs (1.6.145)
#include <memory>
#include <cstdio>
#include <vector>
#include <deque>
#include <array>
#include <span>
#include <algorithm>
#include <string>
using namespace std;
static string word(const char *s) { string w = s; w += "-of-a-long-name-past-sixteen"; return w; }
static void show(const char *what, vector<string> *v) {
    printf("%s:", what);
    for (size_t i = 0; i < v->size(); i++) printf(" %.5s", (*v)[i].c_str());
    printf("\n");
}
int main() {
    vector<string> v;
    v.push_back(word("pear"));
    v.push_back(word("apple"));
    v.push_back(word("fig"));
    v.push_back(word("kiwi"));
    v.push_back(word("apple"));
    sort(v.begin(), v.end());
    show("sort", &v);
    reverse(v.begin(), v.end());
    show("reverse", &v);
    stable_sort(v.begin(), v.end());
    show("stable_sort", &v);
    reverse(v.begin(), v.end());
    partial_sort(v.begin(), v.begin() + 2, v.end());
    printf("partial_sort: %.5s %.5s\n", v[0].c_str(), v[1].c_str());
    sort(v.begin(), v.end());
    string a = word("apple"), k = word("kiwi"), z = word("zzz");
    printf("count %zu %zu\n", (size_t)count(v.begin(), v.end(), a), (size_t)count(v.begin(), v.end(), z));
    printf("find %zu %zu\n", (size_t)(find(v.begin(), v.end(), k) - v.begin()), (size_t)(find(v.begin(), v.end(), z) - v.begin()));
    printf("min %zu max %zu\n", (size_t)(min_element(v.begin(), v.end()) - v.begin()), (size_t)(max_element(v.begin(), v.end()) - v.begin()));
    printf("lower %zu upper %zu\n", (size_t)(lower_bound(v.begin(), v.end(), a) - v.begin()), (size_t)(upper_bound(v.begin(), v.end(), a) - v.begin()));
    printf("search %d %d\n", (int)binary_search(v.begin(), v.end(), k), (int)binary_search(v.begin(), v.end(), z));
    vector<string> w = v;
    printf("equal %d", (int)equal(v.begin(), v.end(), w.begin(), w.end()));
    w.pop_back();
    printf(" %d less %d %d\n", (int)equal(v.begin(), v.end(), w.begin(), w.end()), (int)lexicographical_compare(w.begin(), w.end(), v.begin(), v.end()), (int)lexicographical_compare(v.begin(), v.end(), w.begin(), w.end()));
    printf("len %zu %zu, %.5s\n", v.size(), w.size(), v[4].c_str());
    deque<string> d;
    d.push_back(word("b"));
    d.push_front(word("c"));
    d.push_back(word("a"));
    sort(d.begin(), d.end());
    printf("deque: %.1s %.1s %.1s\n", d[0].c_str(), d[1].c_str(), d[2].c_str());
    array<string, 3> r;
    r[0] = word("y");
    r[1] = word("x");
    r[2] = word("w");
    sort(r.begin(), r.end());
    printf("array: %.1s %.1s %.1s\n", r[0].c_str(), r[1].c_str(), r[2].c_str());
    span<string> s(v);
    reverse(s.begin(), s.end());
    printf("span: %.5s, vector: %.5s\n", s[0].c_str(), v[0].c_str());
    vector<vector<int>> vv;
    vector<int> e1 = {3, 1};
    vector<int> e2 = {2};
    vv.push_back(e1);
    vv.push_back(e2);
    sort(vv.begin(), vv.end());
    printf("vv: %d %zu\n", vv[0][0], vv[1].size());
    string s1 = word("one"), s2 = word("two");
    swap(s1, s2);
    vector<int> x = {1, 2}, y = {3};
    swap(x, y);
    printf("swap: %.3s %.3s, %zu %zu\n", s1.c_str(), s2.c_str(), x.size(), y.size());
    vector<unique_ptr<int>> vp;
    for (int i = 1; i <= 3; i++) vp.push_back(make_unique<int>(i));
    reverse(vp.begin(), vp.end());
    printf("own: %d %d %d\n", *vp[0], *vp[1], *vp[2]);
    return 0;
}
