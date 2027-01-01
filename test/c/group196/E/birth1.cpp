// a global that a call's prvalue is
#include <cstdio>
#include <list>
#include <string>
struct S { int a; unsigned long me; S(int x) : a(x), me((unsigned long) this) { printf("c%d ", x); } S(const S &o) : a(o.a), me((unsigned long) this) { printf("copy "); } ~S() { printf("%sd%d ", me == (unsigned long) this ? "" : "BAD", a); } }; S mk(int k) { return S(k); } S mk2(std::string s) { return S((int) s.size()); }
struct P { int x; P *p; }; P mp() { P q{3, nullptr}; return q; }
std::list<int> ml() { return {1, 2, 3}; }
S g1 = mk(5); S g2 = mk(6), g3(mk(7)); S g4{mk(8)}; S g5 = mk2("hello"); P gp = mp(); std::list<int> gl = ml(); namespace n { S g6 = mk(9); } struct M { static S s; static S t; }; S M::s = mk(10); S M::t = S(11); static S g7 = true ? mk(12) : mk(13); S &r = g1; S g8 = r; S g9 = std::move(r);
std::string gs = std::to_string(77) + "x"; auto ga = mk(14);
int main() { printf("| %d %d %d %d %s %d %d | ", g1.a, gp.x, (int) gl.size(), gl.back(), gs.c_str(), g8.a, ga.a); gl.push_back(4); int t = 0; for (int x : gl) t += x; printf("%d\n", t); }
