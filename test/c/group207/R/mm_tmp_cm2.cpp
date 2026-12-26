extern "C" int printf(const char *, ...);
struct T { int v; T *me; T(int x) : v(x), me(this) {} T(const T &o) : v(o.v), me(this) { printf("c "); } ~T() { printf("~%d%s ", v, me == this ? "" : "!"); } }; T mk(int x) { return T(x); } int g() { return 1; }
T r1(bool c) { return (g(), c ? T(42) : T(58)); } T r2(bool c) { return (g(), c ? mk(42) : T(58)); } T r3() { return (g(), mk(3)); } struct P { T a; int k; };
int main() { bool c = true; { T t = (g(), c ? T(42) : T(58)); } printf("a\n"); { T t = (g(), mk(42)); } printf("b\n"); { T t = r1(c); T u = r2(!c); T w = r3(); } printf("c\n"); { P p{(g(), c ? T(42) : mk(58)), 1}; } printf("d\n"); { const T &x = (g(), c ? mk(42) : T(58)); } printf("e\n"); { T a[2] = {(g(), mk(1)), (g(), T(2))}; } printf("f\n"); return 0; }
