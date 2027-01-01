extern "C" int printf(const char *, ...); int f() { return 7; } struct N { int p, q = 5; };
N n1 = {.p = f()}; static N n2 = {.q = f()}; N n3 = {.p = f(), .q = 3}; N n4[2] = {{.p = f()}, {1}}; struct K { static N m; }; N K::m{.p = f()}; namespace x { N y{.p = f()}; }
int main() { static N s{.p = f()}; N l{.p = f()}; printf("%d %d %d %d %d %d\n", n1.p, n1.q, n2.p, n2.q, n3.p, n3.q); printf("%d %d %d %d\n", n4[0].p, n4[0].q, n4[1].p, n4[1].q); printf("%d %d %d %d %d\n", K::m.p, K::m.q, x::y.p, s.p, l.p); return 0; }
