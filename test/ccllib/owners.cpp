// the twin of owners.c over std::vector, std::deque, std::stack, std::queue, std::priority_queue, std::map,
// std::unordered_map and std::string; it moves an element out where the C program's at, pop and top do
#include <cstdio>
#include <deque>
#include <map>
#include <queue>
#include <stack>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>
static std::vector<int> row(int a, int b) { return std::vector<int>{a, b}; }
static void show(const char *what, const std::vector<std::vector<int>> &vv) {
    printf("%s:", what);
    for (size_t i = 0; i < vv.size(); i++) {
        printf(" [");
        for (size_t j = 0; j < vv[i].size(); j++) printf(j ? " %d" : "%d", vv[i][j]);
        printf("]");
    }
    printf("\n");
}
int main() {
    std::vector<std::vector<int>> vv;
    vv.push_back(row(1, 2)); vv.push_back(row(3, 4)); vv.push_back(row(5, 6));
    vv[0].push_back(9);
    show("vv", vv);
    std::vector<std::vector<int>> ww = vv;
    std::vector<int> taken = std::move(vv.at(1));
    vv.at(1).clear();
    printf("taken %zu, left %zu, equal %d\n", taken.size(), vv[1].size(), vv == ww);
    vv.erase(vv.begin());
    ww.resize(2);
    ww.insert(ww.begin() + 1, row(7, 8));
    show("vv", vv);
    show("ww", ww);
    printf("less %d\n", vv < ww);
    ww.clear();
    printf("cleared %zu\n", ww.size());
    std::vector<std::string> names;
    std::string a = "ann-of-the-long-name";
    std::string b = "bob-of-the-long-name";
    names.push_back(std::move(a));
    names.push_back(std::move(b));
    names[0].append("ette");
    std::string last = std::move(names.back());
    names.pop_back();
    printf("%s %s %zu\n", names[0].c_str(), last.c_str(), names.size());
    std::deque<std::string> d;
    d.push_back("mid-of-the-long-deque");
    d.push_front("first-of-the-long-deque");
    printf("%s %s\n", d[0].c_str(), d[1].c_str());
    std::stack<std::vector<int>> st;
    st.push(row(1, 1));
    st.push(row(2, 2));
    std::vector<int> top2 = std::move(st.top());
    st.pop();
    printf("stack %d %zu\n", top2[0], st.size());
    std::queue<std::string> q;
    q.push("q1-of-the-long-queue");
    q.push("q2-of-the-long-queue");
    std::string out = std::move(q.front());
    q.pop();
    printf("queue %s %zu\n", out.c_str(), q.size());
    std::priority_queue<std::vector<int>> pq;
    pq.push(row(2, 0));
    pq.push(row(9, 1));
    pq.push(row(5, 5));
    std::vector<int> best = pq.top();
    pq.pop();
    printf("pq %d %d %zu\n", best[0], best[1], pq.size());
    std::map<int, std::string> m;
    m.insert({1, "one-of-the-long-map"});
    m.insert({2, "two-of-the-long-map"});
    printf("insert again %d\n", (int)m.insert({1, "uno-of-the-long-map"}).second);
    m.insert_or_assign(2, "zwei-of-the-long-map");
    std::map<int, std::string> m2 = m;
    m.erase(1);
    printf("map %zu %s, copy %zu %s %s\n", m.size(), m[2].c_str(), m2.size(), m2[1].c_str(), m2[2].c_str());
    std::unordered_map<int, std::vector<int>> um;
    um.insert({3, row(3, 3)});
    um.insert({4, row(4, 4)});
    um[3].push_back(30);
    um.erase(4);
    std::unordered_map<int, std::vector<int>> um2 = um;
    um[3].push_back(31);
    printf("umap %zu %zu %d, copy %zu\n", um.size(), um[3].size(), um[3][2], um2[3].size());
    return 0;
}
