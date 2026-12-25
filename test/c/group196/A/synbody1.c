/* C's declaration where a statement or an operand stands (C17 6.8.4, 6.8.5) */
typedef int T;
int f1(int a) { if (a) int zz;
  return b1; }
int f2(int a) { if (a) return 1; else const int zz = 2;
  return b2; }
int f3(int a) { while (a) static int zz;
  return b3; }
int f4(int a) { for (;;) int zz;
  return b4; }
int f5(int a) { do int zz; while (a);
  return b5; }
int f6(int a) { a = int zz;
  return b6; }
int f7(int a) { f1(int zz);
  return b7; }
int f8(int a) { a = 1 + struct s;
  return b8; }
int f9(int a) { if (a) T zz = 3;
  zz = 4;
  return b9; }
int f10(int a) { if (a) struct s { int x; } y;
  return b10; }
int f11(int a) { (int) = a;
  return b11; }
int f12(int a) { switch (a) int zz;
  return b12; }
int f13(int a) { if (a) ; else }
int f14(int a) { do }
int f15(int a) { return (int) a / 2 + sizeof(int) / 2 + b15; }
