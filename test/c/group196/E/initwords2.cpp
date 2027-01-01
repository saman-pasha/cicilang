struct A { A(int); }; struct Agg { int a; };  struct Ag2 { int a, b; };
void f() { Agg x = A(1);
 Ag2 y = A(1);
 A a(1); Ag2 z = a;
 Agg w = a; int i = a; }
