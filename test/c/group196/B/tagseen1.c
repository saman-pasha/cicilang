int g1(void) { return sizeof(struct Q); }
int g2(void) { return sizeof(struct Q); }
int g3(struct Q q) { return 0; }
struct Q g4(void) { }
int g5(void) { struct Q z; return 0; }
struct Q w;
int g6(void) { struct R *p = 0; { struct R z; } return p->a; }
int g7(void) { struct R; struct R z; return 0; }
struct T1 *tp; int g8(void) { return tp->a + sizeof *tp; }
int g9(struct U *p) { return p->a; }
int h1(struct U *p) { return p->a; }
struct U; int h2(struct U *p) { return p->a; }
