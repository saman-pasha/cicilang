// a plain struct that is a class for its member of a class's type, for a static member and for a class that names it as its base, earlier or later, drops what it holds once (1.6.214)
#include "../../run/autodrop.pl"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct P { int a; int g() const { return a; } };
struct S { int k; S() : k(3) { printf("S\n"); } ~S() { printf("~S%d\n", k); } };
struct pm { P p; track<int> t; };
struct in { P p; int k; };
struct out { in i[2]; track<int> t; };
struct wd { S s; track<int> t; };
struct din { S s; int k; };
struct dout { din i; track<int> t; };
struct st { int k; track<int> t; static int count; };
int st::count = 4;
struct base { int k; track<int> t; };
static pm mk(const char *n, int k) { return {P{k}, tracked<int>(n, k)}; }
static base mb(const char *n, int k) { return {k, tracked<int>(n, k)}; }
static int val(pm x) { return x.p.g() + x.t.val; }
static int ref(const pm &x) { return x.p.g() * x.t.val; }
static dout md(const char *n) { dout d; d.t = tracked<int>(n, 1); return d; }
static int early() { base b = {1, tracked<int>("eb", 1)}; base t[2]; t[1].t = tracked<int>("et", 2); const base &c = mb("ec", 3); const auto w = mb("ew", 4); mb("ed", 9); int m = mb("em", 5).t.val; printf("m\n"); return b.k + t[1].t.val + c.k + w.k + m; }
struct derived : base { int n() const { return k + t.val; } };
int main() {
    pm a = {P{1}, tracked<int>("a", 2)}; pm b = mk("b", 3); int n = val(mk("c", 4)); printf("%d\n", n); n = ref(mk("d", 5)); printf("%d\n", n); mk("e", 6); const pm &c = mk("f", 7); const auto &d = mk("g", 8); printf("%d %d\n", c.t.val, d.p.g());
    { out o; o.t = tracked<int>("o", 1); wd w; w.t = tracked<int>("w", 2); w.s.k = 5; wd *p = new wd; p->t = tracked<int>("p", 3); delete p; st s; s.t = tracked<int>("s", 4); printf("%d\n", st::count); }
    md("dd"); n = md("de").t.val; printf("%d\n", n); derived e; e.k = 2; e.t = tracked<int>("i", 5); printf("%d %d\n", e.n(), early()); base f = mb("j", 6); printf("%d\n", f.t.val); return 0;
}
