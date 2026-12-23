/* a call of what nothing declares in a conditional's arm (1.6.196) */
int g(int c) { return c ? ww(1) : 2; }
int g1(int c) { return ww1(1) ? c : 2; }
int g2(int c) { int x = c ? ww2(1) : 2; return x; }
int g3(int c) { return c && ww3(1); }
int g4(int c) { return c ? 1 : ww4(1) + 1; }
int g5(int c, int *p) { return (c ? ww5 : yy5) ? 1 : 2; }
