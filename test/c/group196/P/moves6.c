/* records that hold ccllib's instances: moved, assigned over an old value, returned, copied whole */
#include <vector.pl>
#include <string.pl>
#include <array.pl>
#include <stdio.h>
struct H { vector<int> v; string s; long pad[4]; };
static struct H mk(int n) { struct H h = { 0 }; for (int i = 0; i < n; i++) push(h.v, i); h.s = "held by a struct, long enough for the heap"; h.pad[3] = n; return h; }
int main(void) {
    struct H a = mk(3), b = mk(4);
    a = move(b); a = mk(5);
    struct H *p = &a; *p = mk(6);
    array<int, 20> t = { { 1, 2, 3 } }, u; u = t; u[1] = 9;
    vector<int> v = [1, 2], w; w = move(v); push(w, 3); v = clone(w); v = clone(v);
    printf("%zu %s %ld %d %d %zu %zu\n", len(a.v), c_str(a.s), a.pad[3], t[1], u[1], len(v), len(w));
    return 0;
}
