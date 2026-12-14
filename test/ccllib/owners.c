/* containers of owners (1.6.141; the owner's decision of 2026-12-14, CCLLIB.md's decision 2): a type macro's C text
   is trusted for its elements -- a push moves the element in, at, front, back and pop move it out, an erase, a clear
   and a resize that shrinks drop it, a copy is its type's clone -- over vectors, deques, stacks, queues and priority
   queues of vectors and strings, and maps and unordered maps of owning values. The twin moves out where C does */
#include <stdio.h>
#include <vector.pl>
#include <deque.pl>
#include <stack.pl>
#include <queue.pl>
#include <map.pl>
#include <unordered_map.pl>
#include <string.pl>
static vector<int> row(int a, int b) { vector<int> v; push(v, a); push(v, b); return v; }
static void show(const char *what, const vector<vector<int>> *vv) {
    printf("%s:", what);
    for (size_t i = 0; i < len(*vv); i++) {
        printf(" [");
        for (size_t j = 0; j < len((*vv)[i]); j++) printf(j ? " %d" : "%d", (*vv)[i][j]);
        printf("]");
    }
    printf("\n");
}
int main(void) {
    vector<vector<int>> vv;
    push(vv, row(1, 2)); push(vv, row(3, 4)); push(vv, row(5, 6));
    push(vv[0], 9);
    show("vv", &vv);
    vector<vector<int>> ww = clone(vv);
    vector<int> taken = at(vv, 1);
    printf("taken %zu, left %zu, equal %d\n", len(taken), len(vv[1]), vv == ww);
    erase(vv, 0);
    resize(ww, 2);
    insert(ww, 1, row(7, 8));
    show("vv", &vv);
    show("ww", &ww);
    printf("less %d\n", vv < ww);
    clear(ww);
    printf("cleared %zu\n", len(ww));
    vector<string> names;
    string a = "ann-of-the-long-name";
    string b = "bob-of-the-long-name";
    push(names, a);
    push(names, b);
    append(names[0], "ette");
    string last = pop(names);
    printf("%s %s %zu\n", c_str(names[0]), c_str(last), len(names));
    deque<string> d;
    string x = "mid-of-the-long-deque";
    string f = "first-of-the-long-deque";
    push(d, x);
    push_front(d, f);
    printf("%s %s\n", c_str(d[0]), c_str(d[1]));
    stack<vector<int>> st;
    push(st, row(1, 1));
    push(st, row(2, 2));
    vector<int> top2 = pop(st);
    printf("stack %d %zu\n", top2[0], len(st));
    queue<string> q;
    string q1 = "q1-of-the-long-queue";
    string q2 = "q2-of-the-long-queue";
    push(q, q1);
    push(q, q2);
    string out = pop(q);
    printf("queue %s %zu\n", c_str(out), len(q));
    priority_queue<vector<int>> pq;
    push(pq, row(2, 0));
    push(pq, row(9, 1));
    push(pq, row(5, 5));
    vector<int> best = pop(pq);
    printf("pq %d %d %zu\n", best[0], best[1], len(pq));
    map<int, string> m;
    string one = "one-of-the-long-map";
    string two = "two-of-the-long-map";
    string uno = "uno-of-the-long-map";
    string zwei = "zwei-of-the-long-map";
    insert(m, 1, one);
    insert(m, 2, two);
    printf("insert again %d\n", insert(m, 1, uno));
    insert_or_assign(m, 2, zwei);
    map<int, string> m2 = clone(m);
    erase(m, 1);
    printf("map %zu %s, copy %zu %s %s\n", len(m), c_str(m[2]), len(m2), c_str(m2[1]), c_str(m2[2]));
    unordered_map<int, vector<int>> um;
    insert(um, 3, row(3, 3));
    insert(um, 4, row(4, 4));
    push(um[3], 30);
    erase(um, 4);
    unordered_map<int, vector<int>> um2 = clone(um);
    push(um[3], 31);
    printf("umap %zu %zu %d, copy %zu\n", len(um), len(um[3]), um[3][2], len(um2[3]));
    return 0;
}
