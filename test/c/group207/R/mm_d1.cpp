struct Pl { int a; }; void bump(Pl &&p) { p.a++; }
struct Dq : Pl { int z; }; typedef Pl Tp;
int k2() { Dq d{{5}, 6}; bump((Pl)d); return 1; }
int k3() { Dq d{{5}, 6}; bump(Pl(d)); return 1; }
int k4() { Dq d{{5}, 6}; return ((Pl)d).a; }
int k5() { Dq d{{5}, 6}; return Tp(d).a; }
int k6() { Dq d{{5}, 6}; return Tp((Pl)d).a; }
