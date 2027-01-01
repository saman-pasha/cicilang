/* A FUNCTION THAT A TYPE NAMES, WHOSE PARAMETERS ARE POINTERS (1.6.214): a struct's order, hash and equality in C's own form, and a
   key that owns, which takes such a function alone */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <string.pl>
#include <map.pl>
#include <set.pl>
#include <queue.pl>
#include <unordered_map.pl>
#include <unordered_set.pl>
typedef struct pt { int x, y; } pt;
static int pt_less(const pt *a, const pt *b) { return a->x < b->x || (a->x == b->x && a->y < b->y); }
static unsigned long pt_hash(const pt *p) { return (unsigned long)(p->x * 31 + p->y); }
static int pt_same(const pt *a, const pt *b) { return a->x == b->x && a->y == b->y; }
static int longer(const string *a, const string *b) { return len(*a) > len(*b); }
static size_t first_hash(const string *a) { return (size_t)c_str(*a)[0]; }
static int first_same(const string *a, const string *b) { return c_str(*a)[0] == c_str(*b)[0]; }
int main(void) {
    map<pt, int, pt_less> m; put(m, (pt){2, 1}, 5); put(m, (pt){1, 9}, 6); put(m, (pt){1, 2}, 7); put(m, (pt){1, 9}, 8); printf("%zu %d %d\n", len(m), get(m, (pt){1, 9}), key(m, begin(m)).y);
    set<pt, pt_less> s; insert(s, (pt){1, 1}); insert(s, (pt){1, 1}); insert(s, (pt){0, 5}); printf("%zu %d\n", len(s), key(s, begin(s)).y);
    unordered_map<pt, int, pt_hash, pt_same> u; put(u, (pt){3, 4}, 1); put(u, (pt){3, 4}, 2); put(u, (pt){4, 3}, 3); printf("%zu %d\n", len(u), get(u, (pt){3, 4}));
    priority_queue<pt, pt_less> q; push(q, (pt){1, 2}); push(q, (pt){5, 6}); push(q, (pt){3, 4}); printf("%d ", top(q).x); pop(q); printf("%d\n", top(q).x);
    set<string, longer> t; insert(t, "aa"); insert(t, "bbbb"); insert(t, "cc"); printf("%zu %s\n", len(t), c_str(*key(t, begin(t))));
    unordered_set<string, first_hash, first_same> w; insert(w, "apple"); insert(w, "avocado"); insert(w, "beet"); printf("%zu %d\n", len(w), contains(w, "axe"));
    return 0;
}
