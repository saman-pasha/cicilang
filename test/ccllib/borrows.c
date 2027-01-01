/* containers of borrows (1.6.153; the owner's decision of 2026-12-15, CCLLIB.md's decision 2): an element that holds a
   pointer that it does not own is taken, and its container is a borrow of each source that it is given -- string
   literals, a global array, a global buffer and a local buffer of main's, which outlives each use --, over vectors,
   deques, stacks, queues, maps and unordered maps of `const char *', an optional and a pair of one */
#include <stdio.h>
#include <string.h>
#include <vector.pl>
#include <deque.pl>
#include <stack.pl>
#include <queue.pl>
#include <map.pl>
#include <unordered_map.pl>
#include <optional.pl>
#include <pair.pl>
static const char *greek[] = {"alpha", "beta", "gamma"};
static char shared[16] = "shared";
static size_t chars(const vector<const char *> *v) {
    size_t n = 0;
    for (size_t i = 0; i < len(*v); i++) n += strlen((*v)[i]);
    return n;
}
int main(void) {
    char local[16] = "local";
    vector<const char *> v;
    push(v, "lit"); push(v, greek[1]); push(v, shared); push(v, local);
    printf("vector: %s %s %s %s, %zu chars\n", v[0], v[1], v[2], v[3], chars(&v));
    const char *last = pop(v);
    printf("popped %s, front %s, back %s, %zu left\n", last, front(v), back(v), len(v));
    deque<const char *> d;
    push(d, greek[0]); push_front(d, local); push(d, "end");
    printf("deque: %s %s %s\n", front(d), d[1], back(d));
    stack<const char *> s;
    push(s, greek[2]); push(s, local);
    printf("stack: %s", pop(s)); printf(" %s\n", top(s));
    queue<const char *> q;
    push(q, shared); push(q, greek[0]);
    printf("queue: %s", pop(q)); printf(" %s\n", front(q));
    map<int, const char *> m;
    insert(m, 2, local); insert(m, 1, "one"); insert(m, 3, greek[2]);
    printf("map:");
    for (size_t p = begin(m); p != end(m); p = next(m, p)) printf(" %d=%s", key(m, p), value(m, p));
    printf("\n");
    unordered_map<int, const char *> u;
    insert(u, 7, local); insert(u, 8, "eight");
    printf("unordered: %s %s %d\n", at(u, 7), at(u, 8), contains(u, 9));
    optional<const char *> o;
    emplace(o, local);
    printf("optional: %s\n", has_value(o) ? value(o) : "none");
    pair<const char *, int> pr = {local, 5};
    printf("pair: %s %d\n", pr.first, pr.second);
    clear(v);
    printf("cleared: %zu\n", len(v));
    return 0;
}
