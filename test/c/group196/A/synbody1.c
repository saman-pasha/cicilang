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
