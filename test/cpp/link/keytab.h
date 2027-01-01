// classes whose key function one unit defines (Itanium 5.2.3; 1.6.172): K's is f, P's is h; D and Q have none
struct K { virtual int f(); virtual ~K(); int v = 4; };
struct P { virtual int g() = 0; virtual int h(); };
struct D : K { int f() override { return 2; } };
struct Q : P { int g() override { return 7; } };
int useP(P *p);
int makeK();
int sameTable(K *a);
