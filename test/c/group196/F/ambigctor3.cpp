struct W { W(long) {} W(unsigned long) {} };
void take(W);
int tk(W w) { return 1; }
int tk2(int, const W &q) { return 1; }
int tk2(int, int, const W &q) { return 1; }
void g3() { take(8); tk(3); tk2(1, 2); }
