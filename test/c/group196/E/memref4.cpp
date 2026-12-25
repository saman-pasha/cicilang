struct S { const int c = 1;
int &n() { return c; }
int &g() const { return c; }
int d; const int &e() { return d; }
int &f() const { int &q = d; return q; }
int &i() { int &q = c; return q; } int &j() { return this->c; } }; S so; int &l = so.c;
