// A class's or an enumeration's name that an object of its name hides, and a typedef's (1.6.214).
struct P1 { int k; };
int f1(int P1) { P1 x; return 0; }
struct P2 { int k; };
int f2() { P2 P2; P2 x; return 0; }
struct P3 { int k; };
int P3;
P3 x3;
struct P4 { int k; };
int f4(int P4) { P4 *q = 0; return 0; }
enum P5 { A5 };
int f5(int P5) { P5 x = A5; return x; }
struct P6 { int k; }; int g6(P6);
int P6(int a) { return a; }
int h6() { struct P6 x; return P6(3); }
P6 y6;
typedef struct P7 { int k; } P7;
int f7(int P7) { P7 x; return 0; }
// ... what stands beside them and is taken
struct P8 { int k; };
int f8(int P8) { return sizeof(P8) + sizeof(struct P8); }
int f9(int P8) { { struct P8 { int j; }; P8 x; x.j = 3; } return P8; }
int f10(struct P8 *P8) { struct P8 x = *P8; return x.k; }
int P11;
int f11() { struct P11 { int j; }; P11 x; x.j = 3; return x.j; }
typedef int P12;
int f12(int P12) { P12 * P12; { typedef long P12; P12 x = 3; return x; } return (P12) + 3; }
// ... an assignment whose place names nothing
int f13(int a) { a * z1 = 0; a + z2 = 0; a * z3 += 1; -z4 = 1; return 0; }
