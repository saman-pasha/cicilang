void f(int, ...); int x, b[4];
void g1(void) { int a[] = {1, 2; }; }
void g2(void) { f(1; ); }
void g3(void) { f(1, 2;); }
void g4(void) { int q = (1;); }
void g5(void) { int a[3;]; }
void g6(void) { x = b[1;]; }
void g7(void) { if (x;) x = 1; }
void g8(void) { while (x;) x = 1; }
void g9(void) { struct p { int a, b; } s = { 1, 2; }; }
int h[] = { 1, 2; };
int h3[] = { 1; };
void g10() { switch (x;) { case 1: ; } }
int f2(int a, int b;) { return a; }
int f3(int;);
int (*f4)(int a;);
struct s { int a; int f5; } q = { .a = 1; };
int y = sizeof(x;);
int z1() { do ; while (x;); return x; }
int last(void) { return u1; }
