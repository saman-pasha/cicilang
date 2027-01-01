struct A { A(int); }; struct Agg { int a; };  struct Ag2 { int a, b; }; struct Ad { int a; ~Ad(); }; struct Ac { Ac(int, int); int a; }; int h();
Agg g1 = A(1);
Ag2 g2 = A(1);
Ad g3 = A(1);
Ac g4 = A(1);
int g5 = A(1);
int *g6 = A(1);
Agg g8 = h();
