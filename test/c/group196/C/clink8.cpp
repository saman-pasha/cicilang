extern "C" int printf(const char *, ...);
extern "C" int h(int x);
int h(const char *) { return 9; }
extern "C" int h(int x) { return x + 1; }
int (*g1)(int) = h; int (*g2)(int) = &h; int (*g3)(const char *) = h;
int (*ret())(int) { return h; }
struct A { int (*m)(int); int (*n)(const char *); };
int main() { A a = { h, h }; int (*z)(int); z = h; printf("%d %d %d %d %d %d %d\n", g1(1), g2(2), g3("a"), ret()(3), a.m(4), a.n("b"), z(5)); }
