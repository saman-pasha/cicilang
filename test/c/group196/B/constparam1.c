typedef struct { int a; } S; typedef const S CS; int f1(const S s); int f2(const int n, char *const p, const volatile S v, CS c, const long l); struct Q { int z; } q; S s; S *ps;
void g(char *c, int k) { f1(ps); f1(q); f1(3); f2(c, 3, q, s, 0); f2(1, c, ps, s, c); f2(1, c, s, q, 2); f2(1, c, s, s, "a"); f1(&s); }
