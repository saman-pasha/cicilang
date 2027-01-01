enum { X = 1.5 > 1, Y = 2.0 < 1 ? 3 : 4 };
int a[(1.5 > 1) + 1];
struct S { int b : 1.5 > 1; };
int f(int n) { switch (n) { case 1.5 > 1: return X; } return sizeof a + Y; }
