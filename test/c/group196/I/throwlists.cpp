// the items of a braced list that own, where a later one throws: an assignment's, a return's, an argument's, a constructor's initializer's and several declarators' (1.6.214)
#include "../../run/autodrop.pl"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct two { track<int> a, b; };
struct cnt { int k; track<int> t; int m; };
static int seq;
static int nx() { return ++seq; }
static track<int> tk(const char *n, int k) { printf("make %s\n", n); if (k == 9) throw k; return tracked<int>(n, k); }
static two mk(int k) { return {tk("ra", 1), tk("rb", k)}; }
static cnt mc(int k) { return {nx(), tk("c", k), nx()}; }
struct box { cnt c; box(const cnt &x, int k) : c({x.k, tk("box", k), nx()}) {} };
static int show(two t) { return t.a.val + t.b.val; }
static int ref(const two &t, const cnt &c) { return t.a.val + c.k; }
int main() {   // an assignment drops the old value whole, its members in the reverse of their order
    for (int k = 8; k < 10; k++) for (int c = 0; c < 7; c++) try {
        printf("-- %d %d\n", k, c); two u = {tk("ua", 1), tk("ub", 2)};
        switch (c) { case 0: { two p = {tk("pa", 1), tk("pb", 2)}, q = {tk("qa", 3), tk("qb", k)}; printf("%d\n", q.b.val); break; } case 1: u = {tk("na", 1), tk("nb", k)}; printf("%d\n", u.b.val); break;
        case 2: { two t[2]; t[1] = {tk("ea", 4), tk("eb", k)}; printf("%d\n", t[1].a.val); break; } case 3: { int n = show(mk(k)); printf("%d\n", n); break; } case 4: { int n = show({tk("sa", 1), tk("sb", k)}); printf("%d\n", n); break; }
        case 5: { cnt z = mc(k); printf("%d %d\n", z.k, z.m); box y(mc(1), k); printf("%d\n", y.c.m); break; } case 6: printf("%d\n", ref({tk("fa", 1), tk("fb", 2)}, {nx(), tk("fc", k), nx()})); }
    } catch (int e) { printf("caught %d %d\n", e, seq); }
    return 0;
}
