struct Ent { int k; }; static Ent tab[3];
Ent *viabind(int k) { Ent *p = tab; Ent *&q = p; if (k) q = new Ent; return p; }
int main() { Ent *e = viabind(1); return e->k; }
