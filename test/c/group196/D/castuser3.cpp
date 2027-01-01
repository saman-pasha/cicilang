struct Id { int v; Id(int x) : v(x) {} };
struct Box4 { Box4(Id &p); };
struct Gives { operator Id() const; };
struct GivesR { operator Id &() const; };
void f(Gives g, GivesR r) { Box4 q(r); (void)Box4(r); (void)(Box4)r; Box4 h(g); }
void g(Gives g) { (void)Box4(g); }
void h(Gives g) { (void)(Box4)g; }
void i(Gives g) { (void)static_cast<Box4>(g); }
