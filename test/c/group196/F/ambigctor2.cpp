struct W { W(long) {} W(unsigned long) {} };
struct C { W w; C() : w(3L) {} };
void take(W);
W g1() { return W(6); }
W g2() { return (W)7; }
void g3() { take(8); }
W g4() { return static_cast<W>(9); }
W *g5() { return new W(3); }
void g6() { W a[2] = {1L, 2}; }
W g7() { return {3}; }
struct K : W { K() : W(1) {} };
void g8() { W r = 5; }
void g9() { W w = {5}; }
void g10(W w) { w = 5; }
