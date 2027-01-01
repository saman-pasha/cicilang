// the twin of borrows.c over std::vector, std::deque, std::stack, std::queue, std::map, std::unordered_map,
// std::optional and std::pair of const char *
#include <cstdio>
#include <cstring>
#include <deque>
#include <map>
#include <optional>
#include <queue>
#include <stack>
#include <unordered_map>
#include <utility>
#include <vector>
static const char *greek[] = {"alpha", "beta", "gamma"};
static char shared[16] = "shared";
static size_t chars(const std::vector<const char *> &v) {
    size_t n = 0;
    for (size_t i = 0; i < v.size(); i++) n += strlen(v[i]);
    return n;
}
int main() {
    char local[16] = "local";
    std::vector<const char *> v;
    v.push_back("lit"); v.push_back(greek[1]); v.push_back(shared); v.push_back(local);
    printf("vector: %s %s %s %s, %zu chars\n", v[0], v[1], v[2], v[3], chars(v));
    const char *last = v.back(); v.pop_back();
    printf("popped %s, front %s, back %s, %zu left\n", last, v.front(), v.back(), v.size());
    std::deque<const char *> d;
    d.push_back(greek[0]); d.push_front(local); d.push_back("end");
    printf("deque: %s %s %s\n", d.front(), d[1], d.back());
    std::stack<const char *> s;
    s.push(greek[2]); s.push(local);
    printf("stack: %s", s.top()); s.pop(); printf(" %s\n", s.top());
    std::queue<const char *> q;
    q.push(shared); q.push(greek[0]);
    printf("queue: %s", q.front()); q.pop(); printf(" %s\n", q.front());
    std::map<int, const char *> m;
    m.insert({2, local}); m.insert({1, "one"}); m.insert({3, greek[2]});
    printf("map:");
    for (auto &kv : m) printf(" %d=%s", kv.first, kv.second);
    printf("\n");
    std::unordered_map<int, const char *> u;
    u.insert({7, local}); u.insert({8, "eight"});
    printf("unordered: %s %s %d\n", u.at(7), u.at(8), (int)u.count(9));
    std::optional<const char *> o;
    o.emplace(local);
    printf("optional: %s\n", o.has_value() ? *o : "none");
    std::pair<const char *, int> pr = {local, 5};
    printf("pair: %s %d\n", pr.first, pr.second);
    v.clear();
    printf("cleared: %zu\n", v.size());
    return 0;
}
