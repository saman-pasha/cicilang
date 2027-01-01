/* braced lists whose items are calls' values of a type that has a drop: arrays of records, of instances, nested, compound literals */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
#include <string.pl>
#include "../../run/autodrop.pl"
typedef struct { vector<int> a; int n; } pair2;
struct tk { track<int> t; const char *s; };
struct deep { struct tk in[2]; int k; };
static vector<int> make(int n) { vector<int> v; push(v, n); return v; }
static track<int> tr(const char *s, int n) { return tracked<int>(s, n); }
static int first(pair2 p) { return p.a[0] + p.n; }
static int ft(struct tk t) { return t.t.val; }
static struct tk give(int n) { return (struct tk){ tr("give", n), "g" }; }
int main(void) {
    pair2 a[2] = { { make(6), 7 }, { make(8), 9 } }; printf("%d %d %d\n", a[0].a[0], a[1].a[0], a[1].n);
    struct tk b[2] = { { tr("b0", 1), "s" }, { tr("b1", 2) } }; printf("%d%s %d\n", b[0].t.val, b[0].s, b[1].t.val);
    struct deep d = { { { tr("d0", 3), 0 }, { tr("d1", 4), "x" } }, 5 }; printf("%d %d\n", d.in[1].t.val, d.k);
    printf("%d\n", first((pair2){ make(5), 1 })); printf("%d\n", ft((struct tk){ tr("lit", 9), "z" }));
    struct tk g = give(3); g = (struct tk){ tr("again", 4), "a" }; printf("%d %s\n", g.t.val, g.s);
    vector<int> v = make(1); pair2 c[1] = { { v, 2 } }; printf("%d\n", c[0].a[0]);
    struct tk m[2][1] = { { { tr("m0", 1), 0 } }, { { tr("m1", 2), 0 } } }; printf("%d\n", m[1][0].t.val);
    puts("end"); return 0;
}
