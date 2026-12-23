// members, elements, new objects and captures
#include <cstdio>
#include <list>
struct S { int a; unsigned long me; S(int x) : a(x), me((unsigned long) this) { printf("c%d ", x); } S(const S &o) : a(o.a), me((unsigned long) this) { printf("copy "); } ~S() { printf("%sd%d ", me == (unsigned long) this ? "" : "BAD", a); } }; S mk(int k) { return S(k); }
int c = 1; struct W { S s; int k; }; struct V { S s; S t[2]; V(int x) : s(mk(x)), t{mk(x + 1), c ? mk(x + 2) : mk(0)} {} }; struct U { S s = mk(30); S u = c ? mk(31) : mk(32); U() {} }; struct B : S { int z; B(int x) : S(mk(x)), z(x) {} };
W mw() { return W{mk(40), 1}; } std::list<int> ml() { return {1, 2}; } W gw = {mk(50), 2}; W gw2{mk(51), 3}; S ga[2] = {mk(52), mk(53)}; struct LW { std::list<int> l; int k; }; LW glw = {ml(), 1}; std::list<int> gla[2] = {ml(), ml()};
int main() { printf("\n"); W w = {mk(1), 5}; W w2{mk(2), 6}; W wa[2] = {{mk(3), 1}, {mk(4), 2}}; W w3 = mw(); V v(10); U u; B b(20); printf("\n"); W *p = new W{mk(5), 1}; delete p; S *q = new S(mk(6)); delete q; V *r = new V(60); delete r; auto l = [s = mk(7)] { return s.a; }; printf("%d\n", l());
  std::list<int> la[2] = {ml(), ml()}; la[1].push_back(3); LW lw = {ml(), 1}; lw.l.push_back(9); glw.l.push_back(8); gla[1].push_back(7); printf("%d %d %d %d\n", (int) la[1].size(), lw.l.back(), glw.l.back(), gla[1].back()); static W sw = {mk(70), 1}; static S sa[2] = {mk(71), mk(72)}; const W &rw = W{mk(73), 1}; printf("%d\n", rw.k); }
