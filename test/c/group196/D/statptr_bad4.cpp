struct Ent { int k; }; static Ent tab[3];
Ent *vialam(int k) { Ent *p = tab; auto f = [&] { p = new Ent; }; if (k) f(); return p; }
int main() { Ent *e = vialam(1); return e->k; }
