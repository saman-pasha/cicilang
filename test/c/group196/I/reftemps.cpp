// a value with a drop bound to a reference parameter -- a function's, a template's, a member function's, a constructor's, an operator's, a pointer's --
// is dropped where its full expression ends, the last made first, in a condition and where an exception leaves too (1.6.214)
#include "../../run/autodrop.pl"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct two { int k; track<int> t; };
static int mk_n;
static two mk(int k) { char b[8]; sprintf(b, "%d", k); return {k, tracked<int>(b, ++mk_n)}; }
static int rt(const two &a) { if (a.k == 9) throw a.k; return a.k; }
static int both(const two &a, const two &b) { if (b.k == 9) throw b.k; return a.k - b.k; }
struct wrap { two t; int m; };
struct only { track<int> u; };
static only mo() { return {tracked<int>("only", 3)}; }
static int so(const only &a) { return a.u.val; }
template<class T> static int gt(const T &a) { return a.k * 2; }
template<class T> static int fw(T &&a) { return a.k * 3; }
static int in(const track<int> &a) { return a.val; }
struct obj { int k; obj(const two &a) : k(a.k) {} int at(const two &a) const { return k + a.k; } static int st(const two &a) { return a.k; } bool operator==(const two &a) const { return k == a.k; } };
int main() {
    printf("%d\n", so(mo())); { wrap w = {mk(50), 1}; printf("%d\n", rt(w.t)); }
    printf("%d\n", rt(mk(1))); printf("%d\n", both(mk(2), mk(3))); printf("%d %d\n", gt(mk(4)), fw(mk(5))); printf("%d\n", in(tracked<int>("in", 7))); printf("%d\n", gt(two{6, tracked<int>("braced", 1)}));
    printf("%d\n", rt({7, tracked<int>("list", 2)})); obj o(mk(8)); printf("%d %d\n", o.at(mk(10)), obj::st(mk(11))); printf("%d\n", o == mk(8)); int (*pf)(const two &) = rt; printf("%d\n", pf(mk(12)));
    if (rt(mk(13)) > 3) printf("in\n"); if (0 && rt(mk(14))) printf("no\n"); if (o.k || rt(mk(15))) printf("or\n"); int i = 0; while (rt(mk(20 + i)) < 22) i++; for (int j = 0; j < rt(mk(1)); j++) printf("for\n");
    do i--; while (both(mk(i), mk(0))); switch (rt(mk(3))) { case 3: printf("three\n"); } int n = o.k > 1 ? rt(mk(30)) : gt(mk(31)); printf("%d\n", n); printf("%d\n", rt(n ? mk(32) : mk(33)));
    for (int c = 0; c < 4; c++) try { if (c == 0) printf("%d\n", rt(mk(9))); if (c == 1) both(mk(2), mk(9)); if (c == 2) if (both(mk(1), mk(9))) printf("no\n"); while (rt(mk(9))) printf("no\n"); } catch (int e) { printf("caught %d\n", e); }
    return 0;
}
