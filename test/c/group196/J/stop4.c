/* a statement that a name begins which nothing declares: the name is said, and the statement ends at its semicolon */
struct S { int x; };
int f1(int p) { int r = p; blent r; return r; }
int f2(int p) { int r = p; blent 0; return r; }
int f3(int p) { blent r = 1; return r; }
int f4(int p) { blent p + 1; return p; }
int f5(struct S m) { blent m.x - 1; return m.x; }
int f6(int p) { blent *q = 0; return p; }
int f7(int p) { if (p) blent p; return p; }
int f8(int p) { blent "s"; return p; }
int f9(int p) { blent (p) p; return p; }
int g1(int p) { blent long y = 10; return p; }
int g2(int p) { blent int y = 10; return y; }
int g3(int p) { blent r, s; return r + s; }
int g4(int p) { blent -p; return p; }
int g5(int p) { blent {p; } return p; }
int g6(int p) { blent !p; return p; }
int j6(int p) { blent *q = 0; return p; }
int j3(int p) { blent r, s; return r + s; }
int g7(int p) { blent t[3]; return p; }
int g8(int p) { blent u = zork; return p; }
int g9(int p) { for (blent i = 0; i < p; i++) p--; return p; }
blent g10;
int h1(blent v) { return v; }
