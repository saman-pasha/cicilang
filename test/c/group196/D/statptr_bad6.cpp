struct Ent { int k; };
const Ent *loc(int k) { Ent t[2] = { { 1 }, { 2 } }; for (const Ent &e : t) if (e.k == k) return &e; return nullptr; }
int main() { const Ent *e = loc(1); return e->k; }
