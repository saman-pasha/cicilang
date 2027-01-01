/* OPERATORS ON INSTANCES, PART 3 (1.6.130): the truth value of an instance -- the condition of an if, a while, a do and
   a for, the first operand of ?:, each operand of && and ||, the operand of ! --, a `!' that is the type macro's own
   function, and the steps: ++a and --a, a++ and a--, two functions each. cicilang++ builds this file too */
#include <stdio.h>
#include "topers3.pl"
static int twice(tally<int> *t) { return *t ? 2 * t->v : -1; }
int main(void) {
    tally<int> a = { 2 }, z = { 0 };
    if (a) printf("a\n");
    if (z) printf("z\n"); else printf("no z\n");
    if (!z) printf("!z\n");
    printf("%d %d %d %d\n", a && z, a || z, a ? 1 : 2, z ? 1 : 2);
    printf("%d %d\n", twice(&a), twice(&z));
    int n = 0;
    while (a) { a--; n++; }
    printf("%d %d\n", n, a.v);
    tally<int> b = ++a;
    tally<int> c = a++;
    printf("%d %d %d\n", a.v, b.v, c.v);
    tally<int> d = --a;
    tally<int> e = a--;
    printf("%d %d %d\n", a.v, d.v, e.v);
    for (tally<int> i = { 3 }; i; --i) printf("%d", i.v);
    printf("\n");
    do { ++z; } while (!z);
    printf("%d\n", z.v);
    int passes = 0;
    do { z--; passes++; } while (z);
    printf("%d %d\n", passes, z.v);
    tally<double> f = { 0.5 };
    f++;
    printf("%d %.1f\n", f ? 1 : 0, f.v);
    toggle<> g = { 1, 0, 0 };
    int x = !g;
    printf("%d %d %d\n", x, g.nots, g.asks);
    if (!g) printf("off\n");
    if (g && a) printf("both\n"); else printf("one\n");
    printf("%d %d\n", g.nots, g.asks);
    int k = 5;
    int *p = &k;
    printf("%d %d\n", !k, !p);
    k++;
    ++k;
    --p;
    p++;
    printf("%d %d\n", k, *p);
    return 0;
}
