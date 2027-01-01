extern "C" int printf(const char *, ...);
struct P { int x = 1, y = 2; int s() const { return x * 10 + y; } }; struct Q { P p; int z = 3; }; struct R { int a; R(int a) : a(a) {} R(int a, int b) : a(a + b) {} };
struct W { P p; Q q; }; P gp;
int main() { P p; p = {.y = 5}; printf("%d\n", p.s()); p = {.x = 7}; printf("%d\n", p.s()); p = {.x = 3, .y = 4}; printf("%d\n", p.s()); Q q; q = {.p = {.y = 9}}; printf("%d %d\n", q.p.s(), q.z); q = {.z = 6}; printf("%d %d\n", q.p.s(), q.z); W w; w.q = {.p = {8, 8}, .z = 1}; w.p = {.y = 0}; printf("%d %d %d\n", w.q.p.s(), w.q.z, w.p.s()); gp = {.y = 4}; P *pp = &gp; *pp = {.x = 2}; printf("%d\n", gp.s()); R r(1); r = {2, 3}; printf("%d\n", r.a); }
