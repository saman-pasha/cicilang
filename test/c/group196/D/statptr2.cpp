extern "C" int printf(const char *, ...);
struct Ent { int k, v; } table[] = { { 1, 10 }, { 2, 20 }, { 3, 30 } }; static int nums[3] = { 4, 5, 6 };
const Ent *a(int k) { for (const Ent &e : table) if (e.k == k) return &e; return nullptr; }
const Ent *b(int k) { const Ent &e = table[k]; return &e; }
Ent *c(int k) { for (auto &e : table) { if (e.k == k) return &e; } return 0; }
const int *d(int k) { for (const int &e : nums) if (e == k) return &e; return nullptr; }
Ent *f(int k) { for (Ent *p = table; p != table + 3; ++p) if (p->k == k) return p; return nullptr; }
Ent *g(int k) { Ent &r = table[k]; Ent *p = &r; return p; }
int use(int k) { if (const Ent *e = a(k)) return e->v; return -1; }
int main() { const Ent *p = a(2); const Ent *q = b(1); Ent *r = c(3); const int *s = d(5); Ent *t = f(1), *u = g(0); printf("%d %d %d %d %d %d %d %d\n", p->v, q->v, r->v, *s, t->v, u->v, use(1), use(9)); return 0; }
