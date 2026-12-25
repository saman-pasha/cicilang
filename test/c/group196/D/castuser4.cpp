struct Id { int v; Id(int x) : v(x) {} };
struct Gives { operator Id() const; };
struct GivesR { operator Id &() const; };
struct GivesC { operator const Id &() const; };
struct M { void m(Id &); };
struct Bx { Bx(Id &, int); };
void k(Id &);
void a(Gives g, GivesR r, GivesC c) { k(g); k(r); k(c); }
void b(Gives g, GivesR r, GivesC c) { M().m(g); M().m(r); M().m(c); }
void d(Gives g, GivesR r, GivesC c) { Id &x = g; Id &y = r; Id &z = c; }
void e(Gives g, GivesR r, GivesC c) { Bx x(g, 1); Bx y(r, 1); Bx z(c, 1); }
