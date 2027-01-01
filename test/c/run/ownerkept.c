/* what the rule of a value that owns, copied out of a borrowed place, keeps (1.6.141): a struct moved whole by its
   name, a field read through a pointer that borrows it, a write through the place that a vector of vectors gives and through
   a pointer to it, and a pointer that reads an element of a vector of own pointers before any change of the vector; a map and an unordered
   map of own pointers, whose insert of a key there frees the value that it keeps nowhere */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
#include <map.pl>
#include <unordered_map.pl>
struct S { own char *name; int n; };
int main(void) {
    struct S a = { malloc(8), 1 };
    struct S b = { malloc(8), 2 };
    strcpy(a.name, "left");
    strcpy(b.name, "right");
    const struct S *pb = &b;
    printf("%s %d %s %d %d\n", a.name, a.n, b.name, b.n, pb->name[0] + pb->n);
    struct S c = a;
    printf("%s\n", c.name);
    free(c.name);
    free(b.name);
    vector<vector<int>> vv;
    vector<int> r;
    push(r, 1);
    push(vv, r);
    push(vv[0], 2);
    vector<int> *p = &vv[0];
    push(*p, 3);
    printf("%zu %d\n", len(vv[0]), vv[0][2]);
    vector<own char *> names;
    own char *n0 = malloc(4);
    strcpy(n0, "ann");
    push(names, n0);
    char *s = names[0];
    printf("%s %zu\n", s, len(names));
    map<int, own char *> mo;
    unordered_map<int, own char *> uo;
    for (int i = 0; i < 3; i++) {
        own char *k = malloc(2);
        own char *u = malloc(2);
        k[0] = (char)('a' + i); k[1] = 0;
        u[0] = (char)('x' + i); u[1] = 0;
        insert(mo, i % 2, k);
        insert(uo, i % 2, u);
    }
    erase(mo, 0);
    erase(uo, 1);
    printf("%zu %s %zu %s\n", len(mo), mo[1], len(uo), uo[0]);
    return 0;
}
