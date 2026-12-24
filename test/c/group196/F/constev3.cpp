struct CE { int v; consteval CE(int x) : v(x) {} };
extern "C" int printf(const char *, ...); int f(CE c) { return c.v; }
struct H { CE c; H() : c(4) {} }; CE g(7);
int main() { CE *p = new CE(8); printf("%d %d %d %d %d\n", CE(5).v, f(6), H().c.v, g.v, p->v); delete p; }