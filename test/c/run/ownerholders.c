/* holders of own pointers beside the rest of the containers of owners (1.6.142; CCLLIB.md's decision 2): a list, a
   forward list, an array, an optional, a pair, a tuple and a variant of own pointers, literals of them, of the adaptors
   and of an unordered map, each element moved in, a value that a call takes and keeps nowhere freed, and an array of
   strings moved whole, built as C and as C++ */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <list.pl>
#include <forward_list.pl>
#include <array.pl>
#include <optional.pl>
#include <pair.pl>
#include <tuple.pl>
#include <variant.pl>
#include <vector.pl>
#include <deque.pl>
#include <stack.pl>
#include <queue.pl>
#include <unordered_map.pl>
#include <map.pl>
#include <string.pl>
static char *dup(const char *s) { own char *p = (char *)malloc(strlen(s) + 1); strcpy(p, s); return p; }
static string word(const char *s) { string w = s; append(w, "-of-the-long-name"); return w; }
int main(void) {
    list<own char *> l = [dup("l1"), dup("l2")];
    push(l, dup("l3"));
    own char *a = front(l);
    printf("list %s %zu %d\n", a, len(l), l[begin(l)] == NULL);
    free(a);
    erase(l, begin(l));
    printf("removed %zu\n", remove(l, dup("none")));
    forward_list<own char *> fl = [dup("f1")];
    push_front(fl, dup("f0"));
    own char *b = pop_front(fl);
    printf("forward_list %s %zu\n", b, len(fl));
    free(b);
    array<own char *, 2> ar = [dup("a0"), dup("a1")];
    own char *c = at(ar, 1);
    printf("array %s %d %s\n", c, ar[1] == NULL, ar[0]);
    free(c);
    optional<own char *> o;
    emplace(o, dup("o1"));
    emplace(o, dup("o2"));
    own char *d = value(o);
    printf("optional %s %d\n", d, has_value(o));
    free(d);
    emplace(o, dup("o3"));
    own char *g = value_or(o, dup("default"));
    printf("value_or %s\n", g);
    free(g);
    optional<string> r;
    emplace(r, word("reset"));
    reset(r);
    optional<string> keep;
    emplace(keep, word("kept"));
    printf("optional %d %d\n", has_value(r), has_value(keep));
    pair<own char *, int> p = {dup("p1"), 1};
    printf("pair %s %d\n", p.first, p.second);
    tuple<own char *, int> t = {dup("t1"), 2};
    printf("tuple %s %d\n", get<0>(t), t._1);
    variant<int, own char *> v;
    (void)emplace<1>(v, dup("v1"));
    printf("variant %zu %s\n", index(v), get<1>(v));
    (void)emplace<0>(v, 3);
    printf("variant %zu %d\n", index(v), get<0>(v));
    vector<own char *> vv = [dup("w1"), dup("w2")];
    printf("vector %zu %s\n", len(vv), vv[1]);
    own char *np = dup("named");
    vector<own char *> nv = [np];
    printf("named %s\n", nv[0]);
    int k1 = 1;
    map<int, string> md = [k1: word("first"), k1: word("second")];
    printf("map %zu %s\n", len(md), c_str(md[1]));
    deque<string> dq = [word("d1"), word("d2")];
    stack<string> st = [word("s1"), word("s2")];
    queue<string> q = [word("q1")];
    priority_queue<string> pq = [word("p1"), word("p3"), word("p2")];
    unordered_map<int, string> um = [1: word("u1"), 2: word("u2")];
    string top2 = pop(pq);
    printf("adaptors %zu %zu %zu %s %zu %s\n", len(dq), len(st), len(q), c_str(top2), len(um), c_str(um[2]));
    array<string, 3> as = [word("x")];
    array<string, 3> moved = as;
    printf("moved %s [%s]\n", c_str(moved[0]), c_str(as[0]));
    return 0;
}
