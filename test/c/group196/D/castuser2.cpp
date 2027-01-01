struct Id { int v; Id(int x) : v(x) {} };
struct Pl { int v; };
struct Box { Id i; explicit Box(Id x) : i(x) {} };
struct Box3 { Box3(Pl p); };
struct Box4 { Box4(Id &p); };
struct Other { int z; };
struct Gives { operator Id() const; };
void f(const char *s, Other o, Gives g) { (void)Box(s); (void)Box(o); (void)Box3(1); (void)Box3(s); (void)Box3(o); (void)Box4(1); Box b = 1; (void)(Box)s; (void)static_cast<Box>(o); Box d = Box(2);
  (void)Box(g); (void)(Box)g; (void)static_cast<Box>(g); Box e = g; Box4 h(g); (void)Box4(g); (void)Box3(g); (void)Box(1.5); (void)Box(nullptr); (void)static_cast<Box>(3); (void)(Box)4; }
