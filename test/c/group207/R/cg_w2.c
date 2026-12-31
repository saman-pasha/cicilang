int printf(const char *, ...); int puts(const char *);
struct p1 { int x1; };
int go1(void) { struct p1 a1 = { 1 }; { struct p1 { int x1; } b1; b1 = a1; struct p1 *q1 = &a1; return b1.x1; } }
int go2(void) { struct p2 { int x2; }; struct p2 a2 = { 1 }; { struct p2 { int x2; } b2; b2 = a2; struct p2 *q2 = &a2; return b2.x2; } }
int f3(void) { struct p3 { int x3; } a3 = { 1 }; return a3.x3; }
int go3(void) { struct p3 { int x3; } b3 = { 2 }; return f3() + b3.x3; }
struct p4 { int x4; };
int go4(void) { struct p4 a4 = { 1 }; { struct p4 { int y4; } b4; b4 = a4; return b4.y4; } }
int f5(void) { struct s5 { int a5; } x5; struct s5 { int a5; } y5; return 0; }
int g5(void) { struct s5 { int a5; } x5;
  struct s5 { int a5; } y5;
  __auto_type p5 = &x5;
  { struct s5 { int a5; } z5; }
  return 0; }
int main(void) { return 0; }
