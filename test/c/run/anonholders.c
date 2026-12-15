// structs of no tag and no typedef that hold instances (1.6.147): each has a drop of its own, keyed by its members, that
// its objects' scopes call -- a block's local, a global dropped after main, one inside another, an array's elements and a
// loop's local, dropped in each pass -- where the member leaked; built as C and as C++
#include <stdio.h>
#include <vector.pl>
#include <string.pl>
struct { vector<int> v; int k; } g;
int main(void) {
    struct { vector<int> w; string s; } a = {};
    push(a.w, 3); push(a.w, 4); append(a.s, "held");
    printf("%zu %d %s\n", len(a.w), a.w[1], c_str(a.s));
    {
        struct { struct { vector<int> in; } inner; int n; } b = {};
        push(b.inner.in, 7); push(b.inner.in, 8); b.n = 2;
        printf("%zu %d\n", len(b.inner.in), b.n);
    }
    {
        struct { vector<int> e; } arr[2] = {};
        push(arr[0].e, 1); push(arr[1].e, 2); push(arr[1].e, 5);
        printf("%zu %zu\n", len(arr[0].e), len(arr[1].e));
    }
    for (int i = 0; i < 3; i++) {
        struct { vector<int> t; } p = {};
        for (int j = 0; j <= i; j++) push(p.t, j);
        printf("pass %d: %zu\n", i, len(p.t));
    }
    push(g.v, 9); g.k = 1;
    printf("%zu %d\n", len(g.v), g.k);
    return 0;
}
