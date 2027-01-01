/* unordered containers whose keys are pointers: hashed by their address, as C++'s */
#include <stdio.h>
#include <stdlib.h>
#include <unordered_set.pl>
#include <unordered_map.pl>
struct node { int v; struct node *next; };
static int count(struct node *n) { unordered_set<struct node *> seen; int k = 0; while (n && !contains(seen, n)) { insert(seen, n); k++; n = n->next; } return k; }
int main(void) {
    int a = 1, b = 2, x[40]; unordered_set<int *> s; insert(s, &a); insert(s, &b); insert(s, &a); printf("%zu %d %d\n", len(s), contains(s, &a), contains(s, &x[0]));
    for (int i = 0; i < 40; i++) { x[i] = i; insert(s, &x[i]); } printf("%zu %d\n", len(s), contains(s, &x[39])); erase(s, &a); printf("%zu %d\n", len(s), contains(s, &a));
    struct node n3 = { 3, 0 }, n2 = { 2, &n3 }, n1 = { 1, &n2 }; n3.next = &n1; printf("%d\n", count(&n1));
    unordered_map<const int *, int> m; insert(m, &a, 5); insert(m, &b, 6); printf("%d %d %zu\n", at(m, &a), at(m, &b), len(m)); unordered_multiset<void *> w; insert(w, &a); insert(w, &a); printf("%zu\n", count(w, &a)); return 0;
}
