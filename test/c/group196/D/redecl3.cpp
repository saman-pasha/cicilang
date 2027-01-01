// C++'s types and enumerators declared twice in a block, a header of the program's among them (1.6.196)
#include "redecl3.h"
void g1() { enum { P, P }; }
void g2() { typedef int T; typedef long T; }
void g3() { int a; typedef int a; (void)a; }
void g4() { struct L { }; struct L { }; }
void g5(int n) { if (n) { enum { Q }; {  enum { Q }; } enum { Q, Q9 }; } switch (n) { case 1: { using W = int; using W = char; } } }
struct M { void f() { typedef int X; typedef char X; } };
typedef char h_t; enum { H1, H9 };
int last() { return zz; }
