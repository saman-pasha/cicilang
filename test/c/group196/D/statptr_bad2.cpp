struct Ent { int k; }; static Ent tab[3]; void set(Ent *&q) { q = new Ent; }
Ent *viaref(int k) { Ent *p = tab; if (k) set(p); return p; }
int main() { Ent *e = viaref(1); return e->k; }
